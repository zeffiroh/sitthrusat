"""Validate git-hosted content. CI runs this on every PR so a malformed question
or lecture row can never reach production.   python scripts/check-content.py
Exit code 1 on any problem."""
import csv, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
errors = []


def rows(path, cols):
    with open(path, encoding='utf-8', newline='') as f:
        r = csv.reader(f, delimiter='\t', quoting=csv.QUOTE_NONE)
        head = next(r, [])
        if head != cols:
            errors.append('%s: header must be exactly %s' % (path.name, cols))
            return []
        out = []
        for n, row in enumerate(r, start=2):
            if not any(row):
                continue
            if len(row) != len(cols):
                errors.append('%s line %d: %d columns, expected %d' % (path.name, n, len(row), len(cols)))
                continue
            out.append((n, dict(zip(cols, row))))
        return out


QCOLS = ['id', 'domain', 'skill', 'difficulty', 'type', 'question', 'choices', 'answer',
         'answer_value', 'explanation', 'mock_eligible', 'context', 'figure']
seen = set()
QFILES = [ROOT / 'data' / 'qbank' / 'questions.tsv'] + sorted((ROOT / 'data' / 'qbank' / 'packs').glob('*.tsv'))
ALLQ = [(f, n, q) for f in QFILES for n, q in rows(f, QCOLS)]
for f, n, q in ALLQ:
    where = '%s line %d (%s)' % (f.name, n, q['id'])
    if q['id'] in seen:
        errors.append(where + ': duplicate id')
    seen.add(q['id'])
    if q['difficulty'] not in ('easy', 'medium', 'hard'):
        errors.append(where + ': difficulty must be easy|medium|hard')
    if not q['question'].strip():
        errors.append(where + ': empty question')
    if q['type'] == 'mcq':
        letters = re.findall(r'(?:^|\|)\s*([A-D])\)', q['choices'])
        if len(letters) < 2 or q['answer'] not in letters:
            errors.append(where + ': mcq answer %r is not one of its choices %s' % (q['answer'], letters))
    elif not q['answer_value'].strip():
        errors.append(where + ': grid-in needs answer_value')

LECCOLS = ['id', 'title', 'domain', 'skill', 'format', 'yt_id', 'min_tier', 'duration_min',
                    'published_date', 'summary', 'class_id', 'unit', 'syllabus_order']
for lf in ('lectures.tsv', 'lectures-members.tsv'):
    for n, row in rows(ROOT / 'data' / lf, LECCOLS):
        if not re.fullmatch(r'[\w-]{11}', row['yt_id']):
            errors.append('%s line %d: yt_id must be an 11-character YouTube id' % (lf, n))

notes = ROOT / 'data' / 'notes.tsv'
if not notes.exists():
    errors.append('data/notes.tsv missing - run: python scripts/build-content.py')
else:
    for n, row in rows(notes, ['id', 'title', 'body_url', 'published_date', 'summary', 'tags', 'category']):
        if not (ROOT / row['body_url']).exists():
            errors.append('notes.tsv line %d: %s does not exist' % (n, row['body_url']))

cat = ROOT / 'data' / 'catalog.tsv'
CATCOLS = ['id', 'kind', 'title', 'price', 'parent', 'source', 'starts_at', 'capacity', 'active', 'repeatable', 'access_hours']
ids = set()
catrows = rows(cat, CATCOLS)
for n, c in catrows:
    ids.add(c['id'])
for n, c in catrows:
    where = 'catalog.tsv line %d (%s)' % (n, c['id'])
    if c['kind'] not in ('content', 'course', 'class'):
        errors.append(where + ': kind must be content|course|class')
    if not c['price'].isdigit():
        errors.append(where + ': price must be a whole number of credits')
    for par in filter(None, c['parent'].split(',')):
        if par not in ids:
            errors.append(where + ': parent %r is not a catalog id' % par)
    if c['price'] == '0' and c['parent'] and not c['source']:
        errors.append(where + ': a zero-price child needs a source file')
    if c['source'] and not (ROOT / c['source']).exists():
        errors.append(where + ': source %s does not exist' % c['source'])
    if c['source'].startswith('data/notes') and (c['price'] != '0' or c['parent']):
        errors.append(where + ': notes are public; do not price them')

tst = ROOT / 'data' / 'testimonials.csv'      # public file: only the form's export, never the raw answers (emails)
if tst.exists():
    import csv
    with open(tst, encoding='utf-8-sig', newline='') as f:
        for n, r in enumerate(csv.reader(f), 1):
            if (n == 1 and r != ['name', 'about', 'quote']) or (r and len(r) != 3):
                errors.append('testimonials.csv line %d: use "Export for website"; the only columns allowed are name,about,quote' % n)
                break

if errors:
    print('\n'.join('x ' + e for e in errors[:50]))
    print('\n%d problem(s)' % len(errors))
    sys.exit(1)
print('content OK: %d questions' % len(seen))
