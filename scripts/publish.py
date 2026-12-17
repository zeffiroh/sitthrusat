"""Turn data/catalog.tsv into (a) encrypted vault files for the static site and
(b) catalog rows + decryption keys in Neon.

    python scripts/publish.py build _site     # encrypt paid items, strip plaintext from _site
    python scripts/publish.py sync            # upsert catalog + keys into Neon (needs DATABASE_URL)
    python scripts/publish.py cms             # bake tutor edits (cms_content) into data/*.tsv before build

Paid item = `source` set and (price > 0 or it has a parent that unlocks it). Its source file is AES-256-GCM encrypted to
_site/vault/<id>.enc (12-byte nonce || ciphertext+tag). The key is
HMAC-SHA256(VAULT_MASTER_KEY, id), so keys never live in git; Neon only releases a
key to a student who owns the item (see get_key() in db/schema.sql).
Rotate VAULT_MASTER_KEY and redeploy to revoke everything previously shared.
"""
import base64, csv, hashlib, hmac, os, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
COLS = ['id', 'kind', 'title', 'price', 'parent', 'source', 'starts_at', 'capacity', 'active', 'repeatable', 'access_hours']


def items():
    with open(ROOT / 'data' / 'catalog.tsv', encoding='utf-8', newline='') as f:
        r = csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE)
        if r.fieldnames != COLS:
            sys.exit('catalog.tsv header must be exactly %s' % COLS)
        return [row for row in r if row['id']]


def key_for(item_id):
    master = os.environ['VAULT_MASTER_KEY'].encode()
    return hmac.new(master, item_id.encode(), hashlib.sha256).digest()


def paid(row):
    # priced, or owned through a parent item (a pack unlocked by a course/rental)
    return bool(row['source']) and (int(row['price'] or 0) > 0 or bool(row['parent']))


def build(site):
    from cryptography.hazmat.primitives.ciphers.aead import AESGCM
    site = pathlib.Path(site)
    (site / 'vault').mkdir(parents=True, exist_ok=True)
    for row in items():
        if not paid(row):
            continue
        src = ROOT / row['source']
        if not src.exists():
            sys.exit('%s: source %s does not exist' % (row['id'], row['source']))
        nonce = os.urandom(12)
        blob = nonce + AESGCM(key_for(row['id'])).encrypt(nonce, src.read_bytes(), row['id'].encode())
        (site / 'vault' / (row['id'] + '.enc')).write_bytes(blob)
        plain = site / row['source']
        if plain.exists():
            plain.unlink()                      # the plaintext must never be published
        print('encrypted', row['id'], len(blob), 'bytes')


def sync():
    import psycopg
    with psycopg.connect(os.environ['DATABASE_URL']) as con, con.cursor() as cur:
        rows = items()
        for row in sorted(rows, key=lambda x: bool(x['parent'])):   # parents first so the FK holds
            cur.execute(
                """INSERT INTO catalog(id,kind,title,price,parent,starts_at,capacity,active,repeatable,access_hours)
                   VALUES (%s,%s,%s,%s,NULLIF(%s,''),NULLIF(%s,'')::timestamptz,NULLIF(%s,'')::int,%s,%s,NULLIF(%s,'')::int)
                   ON CONFLICT (id) DO UPDATE SET kind=EXCLUDED.kind,title=EXCLUDED.title,price=EXCLUDED.price,
                     parent=EXCLUDED.parent,starts_at=EXCLUDED.starts_at,capacity=EXCLUDED.capacity,active=EXCLUDED.active,repeatable=EXCLUDED.repeatable,access_hours=EXCLUDED.access_hours""",
                (row['id'], row['kind'], row['title'], int(row['price'] or 0), row['parent'], row['starts_at'],
                 row['capacity'], row['active'] not in ('0', 'false', ''), row['repeatable'] in ('1', 'true'), row['access_hours']))
            if paid(row):
                cur.execute("""INSERT INTO content_keys(item_id,key_b64) VALUES (%s,%s)
                               ON CONFLICT (item_id) DO UPDATE SET key_b64=EXCLUDED.key_b64""",
                            (row['id'], base64.b64encode(key_for(row['id'])).decode()))
        # Items removed from the TSV stop being sold; entitlements already granted are kept.
        cur.execute("UPDATE catalog SET active=false WHERE NOT (id = ANY(%s))", ([r['id'] for r in rows],))
    print('synced %d catalog items' % len(rows))


QCOLS = ['id', 'domain', 'skill', 'difficulty', 'type', 'question', 'choices', 'answer',
         'answer_value', 'explanation', 'mock_eligible', 'context', 'figure']
LCOLS = ['id', 'title', 'domain', 'skill', 'format', 'yt_id', 'min_tier', 'duration_min',
         'published_date', 'summary', 'class_id', 'unit', 'syllabus_order']


def cms():
    """Fold the in-site edits into the TSVs of this checkout (CI only; never committed).
    Same id replaces the git row wherever it lives, hidden removes it, new ids append to the
    file their access puts them in (paid/members files are then encrypted by `build`)."""
    import psycopg, re
    with psycopg.connect(os.environ['DATABASE_URL']) as con, con.cursor() as cur:
        cur.execute("SELECT to_regclass('public.cms_content')")
        if cur.fetchone()[0] is None:
            print('cms_content not created yet; skipping'); return
        cur.execute('SELECT kind, id, access, hidden, data, pack FROM cms_content ORDER BY updated_at')
        found = cur.fetchall()
    clean = lambda v: re.sub(r'[\t\r\n]+', ' ', str(v if v is not None else '')).strip()
    data = ROOT / 'data'
    for kind, cols, files, dest in (
            ('question', QCOLS, [data / 'qbank/questions.tsv'] + sorted((data / 'qbank/packs').glob('*.tsv')),
             lambda a, p: data / 'qbank/questions.tsv' if a == 'free' else data / 'qbank/packs' / (p[3:] + '.tsv')),
            ('lecture', LCOLS, [data / 'lectures.tsv', data / 'lectures-members.tsv'],
             lambda a, p: data / ('lectures.tsv' if a == 'free' else 'lectures-members.tsv'))):
        mine = [r for r in found if r[0] == kind]
        ids = {r[1] for r in mine}
        for f in files:                                   # drop every row that cms overrides
            lines = f.read_text(encoding='utf-8').rstrip('\n').split('\n')
            keep = [lines[0]] + [l for l in lines[1:] if l.strip() and l.split('\t', 1)[0] not in ids]
            f.write_text('\n'.join(keep) + '\n', encoding='utf-8', newline='')
        for _, rid, access, hidden, d, pack in mine:
            if hidden:
                continue
            d = {**d, 'id': rid}
            target = dest(access, pack or '')
            if not target.exists():                       # unknown pack: never publish it in plaintext
                print('cms: skipped %s (unknown pack %r)' % (rid, pack)); continue
            with open(target, 'a', encoding='utf-8', newline='') as fh:
                fh.write('\t'.join(clean(d.get(c, '')) for c in cols) + '\n')
        print('cms: %d %s row(s)' % (len(mine), kind))


if __name__ == '__main__':
    cmd = sys.argv[1] if len(sys.argv) > 1 else ''
    if cmd == 'build' and len(sys.argv) == 3:
        build(sys.argv[2])
    elif cmd == 'sync':
        sync()
    elif cmd == 'cms':
        cms()
    else:
        sys.exit(__doc__)
