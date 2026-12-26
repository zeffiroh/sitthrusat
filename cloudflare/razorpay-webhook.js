// Cloudflare Worker: credits a wallet as soon as Razorpay reports a captured payment.
// The GitHub Actions sync (.github/workflows/payments.yml) still runs every few hours as a
// backup; both write the same idempotent row (wallet_ledger.payment_ref is UNIQUE).
//
// Secrets (Cloudflare dashboard -> Worker -> Settings -> Variables and Secrets):
//   DATABASE_URL             Neon connection string
//   RAZORPAY_WEBHOOK_SECRET  the secret entered when creating the Razorpay webhook

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') return new Response('ok');

    const body = await request.text();
    const signature = request.headers.get('x-razorpay-signature') || '';
    if (!(await validSignature(body, signature, env.RAZORPAY_WEBHOOK_SECRET))) {
      return new Response('bad signature', { status: 401 });
    }

    const event = JSON.parse(body);
    if (event.event !== 'payment.captured') return new Response('ignored');

    const p = event.payload.payment.entity;
    const rupees = p.amount / 100;
    const notes = p.notes && typeof p.notes === 'object' ? p.notes : {};
    let code = '';
    for (const [k, v] of Object.entries(notes)) {
      if (k.toLowerCase().replace(/ /g, '_') === 'student_code') { code = String(v || ''); break; }
    }

    const credited = await sql(env,
      `INSERT INTO wallet_ledger(user_id, kind, amount, reason, payment_ref)
       SELECT user_id, 'recharge', $1, 'Razorpay ' || $2, $2 FROM profiles WHERE code = upper(trim($3))
       ON CONFLICT (payment_ref) DO NOTHING RETURNING id`,
      [rupees, p.id, code]);

    if (!credited.rows.length) {
      const seen = await sql(env, 'SELECT 1 FROM wallet_ledger WHERE payment_ref = $1', [p.id]);
      if (!seen.rows.length) {
        await sql(env,
          'INSERT INTO unmatched_payments(payment_id, rupees, notes) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING',
          [p.id, rupees, JSON.stringify(notes)]);
      }
    }
    return new Response('ok');
  },
};

async function validSignature(body, signature, secret) {
  if (!secret || !signature) return false;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const mac = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(body));
  const hex = [...new Uint8Array(mac)].map(b => b.toString(16).padStart(2, '0')).join('');
  if (hex.length !== signature.length) return false;
  let diff = 0;
  for (let i = 0; i < hex.length; i++) diff |= hex.charCodeAt(i) ^ signature.charCodeAt(i);
  return diff === 0;
}

// Neon's HTTP query endpoint: no driver or npm install needed.
async function sql(env, query, params) {
  const host = new URL(env.DATABASE_URL).hostname;
  const r = await fetch(`https://${host}/sql`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Neon-Connection-String': env.DATABASE_URL },
    body: JSON.stringify({ query, params }),
  });
  if (!r.ok) throw new Error('Neon ' + r.status + ': ' + (await r.text()));
  return r.json();
}
