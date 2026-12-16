"""Credit wallets from captured Razorpay payments. Run by .github/workflows/payments.yml
every 5 minutes (and on demand). Replaces the webhook: no server needed, ~5 min delay.

Students pay on your Razorpay Payment Page, which must have a REQUIRED field named
"student_code" (their code from the Account page). Razorpay returns it in payment.notes.
1 rupee = 1 credit. Idempotent: wallet_ledger.payment_ref is UNIQUE, so re-runs are safe.
Env: DATABASE_URL, RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET, LOOKBACK_HOURS (default 72)
"""
import base64, json, os, time, urllib.request
import psycopg

auth = base64.b64encode(('%s:%s' % (os.environ['RAZORPAY_KEY_ID'], os.environ['RAZORPAY_KEY_SECRET'])).encode()).decode()
since = int(time.time()) - int(os.environ.get('LOOKBACK_HOURS', '72')) * 3600


def payments():
    skip = 0
    while True:
        url = 'https://api.razorpay.com/v1/payments?count=100&skip=%d&from=%d' % (skip, since)
        req = urllib.request.Request(url, headers={'Authorization': 'Basic ' + auth})
        items = json.load(urllib.request.urlopen(req, timeout=30)).get('items', [])
        yield from items
        if len(items) < 100:
            return
        skip += 100


credited = unmatched = 0
with psycopg.connect(os.environ['DATABASE_URL']) as con, con.cursor() as cur:
    for p in payments():
        if p.get('status') != 'captured':
            continue
        rupees = p['amount'] / 100
        notes = p.get('notes') or {}
        code = ''
        if isinstance(notes, dict):   # Payment Page keys come from the field label, e.g. student_code / Student Code
            for k, v in notes.items():
                if k.lower().replace(' ', '_') == 'student_code':
                    code = v or ''
                    break
        cur.execute("""INSERT INTO wallet_ledger(user_id,kind,amount,reason,payment_ref)
                       SELECT user_id,'recharge',%s,'Razorpay '||%s,%s FROM profiles WHERE code=upper(trim(%s))
                       ON CONFLICT (payment_ref) DO NOTHING""", (rupees, p['id'], p['id'], code))
        if cur.rowcount:
            credited += 1
            continue
        cur.execute("SELECT 1 FROM wallet_ledger WHERE payment_ref=%s", (p['id'],))
        if not cur.fetchone():                  # no such student code: park it for the tutor
            cur.execute("""INSERT INTO unmatched_payments(payment_id,rupees,notes) VALUES (%s,%s,%s)
                           ON CONFLICT DO NOTHING""", (p['id'], rupees, json.dumps(notes)))
            unmatched += 1
print('credited %d, unmatched %d' % (credited, unmatched))
