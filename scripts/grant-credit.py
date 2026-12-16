"""Tutor action (run from the 'Grant credit' workflow): add credits or free access.
   python scripts/grant-credit.py CODE AMOUNT KIND "reason"      kind: scholarship|refund|recharge
   python scripts/grant-credit.py CODE ITEM_ID --item            grant an item without charging
Env: DATABASE_URL"""
import os, sys
import psycopg

code, what = sys.argv[1].strip().upper(), sys.argv[2]
with psycopg.connect(os.environ['DATABASE_URL']) as con, con.cursor() as cur:
    cur.execute("SELECT user_id FROM profiles WHERE code=%s", (code,))
    row = cur.fetchone()
    if not row:
        sys.exit('no student with code ' + code)
    if '--item' in sys.argv:
        cur.execute("INSERT INTO entitlements(user_id,item_id) VALUES (%s,%s) ON CONFLICT DO NOTHING", (row[0], what))
        print('granted', what, 'to', code)
    else:
        amount, kind, reason = float(what), sys.argv[3], sys.argv[4] if len(sys.argv) > 4 else 'Tutor credit'
        if not (0 < amount <= 100000) or kind not in ('scholarship', 'refund', 'recharge'):
            sys.exit('bad amount or kind')
        cur.execute("INSERT INTO wallet_ledger(user_id,kind,amount,reason) VALUES (%s,%s,%s,%s)", (row[0], kind, amount, reason))
        print('credited', amount, 'to', code)
