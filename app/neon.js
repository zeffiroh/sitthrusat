'use strict';
// Serverless transport. The pages still call fetch(STS_SHEETS_URL?sheet=..) and
// sheetsPost(action, ...); shared.js hands those requests to NeonShim.handle(), which
// answers them from Neon's Data API + Neon Auth. Load this BEFORE shared.js.
//
// UNVERIFIED against a live project (checked only against Neon's docs): the exact
// auth endpoint paths (Better Auth defaults), reading the JWT from the `set-auth-jwt`
// header of GET /get-session, and POST <data-url>/rpc/<fn>. If any differ, fix them
// here only -- nothing else in the site talks to Neon.
(function () {
  const AUTH = (window.STS_NEON_AUTH_URL || '').replace(/\/+$/, '');
  const DATA = (window.STS_NEON_DATA_URL || '').replace(/\/+$/, '');
  window.STS_SHEETS_URL = 'https://neon.local/api';     // sentinel: requests to it are served below
  window.STS_API_URL = window.STS_SHEETS_URL;

  const COL = /^[a-z_][a-z0-9_]*$/;
  const str = v => (v === null || v === undefined ? '' : String(v));
  const strRow = o => Object.fromEntries(Object.entries(o || {}).map(([k, v]) => [k, str(v)]));
  const nowIso = () => new Date().toISOString();
  const newId = p => p + Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
  const ok = o => ({ ok: true, ...o });
  const fail = (error, status) => ({ ok: false, error, status });

  // ── auth + JWT (JWTs last ~15 min; refresh from the session cookie) ──
  let jwt = '', jwtExp = 0;
  async function token() {
    if (jwt && Date.now() < jwtExp) return jwt;
    if (!AUTH) return '';
    try {
      const r = await fetch(AUTH + '/get-session', { credentials: 'include' });
      const t = r.headers.get('set-auth-jwt');
      if (t) { jwt = t; jwtExp = Date.now() + 10 * 60 * 1000; return jwt; }
    } catch { }
    jwt = ''; return '';
  }
  async function authCall(path, body, method = 'POST') {
    const r = await fetch(AUTH + path, { method, credentials: 'include',
      headers: { 'Content-Type': 'application/json' }, body: method === 'GET' ? undefined : JSON.stringify(body) });
    const j = await r.json().catch(() => ({}));
    if (!r.ok) throw new Error(j.message || j.error?.message || 'Request failed.');
    jwt = ''; jwtExp = 0;
    return j;
  }

  // ── PostgREST helpers ──
  async function rest(method, path, { body, prefer } = {}) {
    if (!DATA) throw new Error('Site is not connected to Neon yet (config.js).');
    const t = await token();
    // Neon's Data API rejects requests without a JWT, so signed-out visitors
    // get empty reads (public pages fall back to the static files in data/).
    if (!t) {
      if (method === 'GET') return [];
      throw new Error('Please sign in first.');
    }
    const headers = { 'Content-Type': 'application/json' };
    if (t) headers.Authorization = 'Bearer ' + t;
    if (prefer) headers.Prefer = prefer;
    const r = await fetch(DATA + path, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
    const text = await r.text();
    const j = text ? JSON.parse(text) : null;
    if (!r.ok) throw new Error((j && (j.message || j.hint)) || 'Request failed (' + r.status + ')');
    return j;
  }
  const rpc = (fn, args) => rest('POST', '/rpc/' + fn, { body: args || {} });
  const enc = encodeURIComponent;

  function eqFilters(filters) {
    let q = '';
    for (const [k, v] of Object.entries(filters || {})) {
      if (!COL.test(k) || v === '' || v == null) continue;
      q += `&data->>${k}=eq.${enc(v)}`;
    }
    return q;
  }
  const recRows = async (tbl, filters) =>
    (await rest('GET', `/records?select=data&tbl=eq.${enc(tbl)}${eqFilters(filters)}&order=seq`)).map(r => r.data);

  async function putRecord(tbl, row, upsert) {
    const id = str(row.id) || newId('R');
    await rest('POST', '/records?on_conflict=tbl,id', {
      body: { tbl, id, data: strRow({ ...row, id }) },
      prefer: upsert ? 'resolution=merge-duplicates,return=minimal' : 'resolution=ignore-duplicates,return=minimal' });
    return id;
  }
  const mergeRows = (tbl, match, patch) => rpc('rec_merge', { p_tbl: tbl, p_match: strRow(match), p_patch: strRow(patch) });

  // Students write these rows, and pages put them into HTML (some inside onclick="..."), so make them
  // harmless on the way in: free text is escaped, everything else loses quotes and angle brackets.
  const STUDENT_WRITTEN = new Set(['support_messages', 'bookings', 'responses', 'progress_snapshots', 'together_answers', 'cohort_results', 'duels']);
  const FREE_TEXT = new Set(['message', 'reason', 'notes']);
  const ESC = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
  const safeRow = o => Object.fromEntries(Object.entries(o).map(([k, v]) => [k,
    FREE_TEXT.has(k) ? str(v).replace(/[&<>"']/g, c => ESC[c])
      : /name$/.test(k) ? str(v).replace(/[<>"`]/g, '') : str(v).replace(/[<>"'`\\]/g, '')]));

  // ── session ──
  const getUser = () => { try { return JSON.parse(localStorage.getItem('sts_user')); } catch { return null; } };
  async function loadMe() {
    const me = await rpc('me');
    if (!me) throw new Error('No profile for this account.');
    try { localStorage.setItem('sts_token', 'session'); } catch { }
    return me;
  }

  // ── reads: GET ?sheet=NAME&filter=... ──
  async function read(sheet, q) {
    const filters = {};
    for (const [k, v] of Object.entries(q)) if (!['sheet', 'callback', 'tutor_key'].includes(k)) filters[k] = v;
    const u = getUser(), tutor = u?.role === 'tutor';

    if (sheet === 'together_poll') {
      const sid = q.session_id || '', idx = q.question_idx || '0';
      const [sess, answers, wb] = await Promise.all([
        recRows('together_sessions', { id: sid }), recRows('together_answers', { session_id: sid }).then(a => a.map(safeRow)),
        recRows('whiteboards', { session_id: sid, question_idx: idx })]);
      return ok({ session: sess[0] || null, answers, whiteboard: wb[0] || null });
    }
    if (sheet === 'students') {
      let rows;
      if (tutor) rows = (await rest('GET', '/profiles?select=code,name,email,created_at&role=eq.student&order=created_at'))
        .map(p => ({ code: p.code, name: p.name, email: p.email, tier: 'student', enrolled_since: str(p.created_at).slice(0, 10) }));
      else rows = (await rpc('directory')).map(p => ({ code: p.code, name: p.name, tier: 'student', enrolled_since: str(p.enrolled_since) }));
      rows = rows.filter(r => Object.entries(filters).every(([k, v]) => !v || str(r[k]).toLowerCase() === v.toLowerCase()));
      return ok({ sheet, rows: rows.map(r => safeRow(strRow(r))), count: rows.length });
    }
    if (sheet === 'wallet') {
      const code = filters.student_code;
      const f = code ? `&profiles.code=eq.${enc(code)}` : '';
      const led = await rest('GET', `/wallet_ledger?select=id,kind,amount,reason,payment_ref,created_at,profiles!inner(code)${f}&order=id`);
      const rows = led.map(l => strRow({ id: 'WL' + l.id, student_code: l.profiles.code, type: l.kind, amount: l.amount,
        reason: l.reason, payment_ref: l.payment_ref, timestamp: new Date(l.created_at).toISOString(), status: 'confirmed' }));
      // approved requests already have their own ledger row, so listing them too would count the money twice
      const pend = (await recRows('wallet_requests', code ? { student_code: code } : {})).filter(r => r.status !== 'confirmed').map(safeRow);
      return ok({ sheet, rows: [...rows, ...pend], count: rows.length + pend.length });
    }
    if (sheet === 'classes' && !tutor && u) {
      // Students get a redacted list: Meet link, recording and notes only for their own classes.
      let rows;
      try { rows = await rpc('class_list'); }
      catch (e) {                                              // database not updated yet: old direct read
        rows = await recRows('classes', {});
        if (!rows.length) throw e;
      }
      rows = rows.filter(r => Object.entries(filters).every(([k, v]) => !v || str(r[k]) === v));
      return ok({ sheet, rows, count: rows.length });
    }
    const rows = (await recRows(sheet, filters)).map(r => STUDENT_WRITTEN.has(sheet) ? safeRow(r) : r);
    return ok({ sheet, rows, count: rows.length });
  }

  // ── writes: POST {action, sheet, data, id_field, id_value} ──
  async function write(b) {
    const { action, sheet: table, data = {}, id_field, id_value } = b;

    if (action === 'signup') {
      if (String(data.password || '').length < 8) return fail('Password must be at least 8 characters.');
      await authCall('/sign-up/email', { email: String(data.email).trim().toLowerCase(), password: data.password, name: data.name });
      await rpc('create_profile', { p_name: data.name, p_email: String(data.email).trim().toLowerCase() });
      const me = await loadMe();
      return ok({ ...me, token: 'session' });
    }
    if (action === 'login') {
      await authCall('/sign-in/email', { email: String(data.email || '').trim().toLowerCase(), password: data.password });
      let me; try { me = await loadMe(); } catch { await rpc('create_profile', { p_name: '', p_email: data.email }); me = await loadMe(); }
      return ok({ ...me, token: 'session' });
    }
    if (action === 'request_password_reset') {
      await authCall('/request-password-reset', { email: String(data.email || '').trim().toLowerCase(),
        redirectTo: location.origin + location.pathname.replace(/[^/]*$/, '') + 'login.html' }).catch(() => { });
      return ok({});
    }
    if (action === 'reset_password') {
      await authCall('/reset-password', { newPassword: data.password, token: data.token });
      return ok({});
    }
    if (action === 'create_razorpay_order' || action === 'verify_razorpay_payment')
      return fail('Top-ups are made on the payment page now (credits usually arrive within minutes).');

    if (action === 'spend') {
      const bal = await rpc('purchase', { p_item: String(data.item) });
      return ok({ balance: bal });
    }
    if (action === 'cancel_spot') {
      return ok({ refund: Number(await rpc('cancel_spot', { p_class: str(data.class_id) })) || 0 });
    }
    if (action === 'book_class') return ok(await rpc('book_class', { p_class: str(data.class_id) }));
    if (action === 'confirm_booking')
      return ok(await rpc('confirm_booking', { p_booking: str(data.booking_id), p_class: data.class_row ? strRow(data.class_row) : null, p_slot: data.slot_id || null }));
    if (action === 'create_class')
      return ok(await rpc('create_class', { p_class: strRow(data.class_row), p_codes: str(data.student_codes), p_charge: data.charge === true }));
    if (action === 'cancel_class') return ok(await rpc('cancel_class', { p_class: str(data.class_id) }));
    if (action === 'support_send') {
      const u = getUser(), tutor = u?.role === 'tutor';
      const code = tutor ? data.student_code : u.code;
      if (!code || !data.message) return fail('Missing fields.');
      const id = newId('SM');
      await putRecord('support_messages', { id, student_code: code, sender: tutor ? 'tutor' : 'student',
        message: String(data.message).slice(0, 2000), timestamp: nowIso(), read: '0' });
      return ok({});
    }
    if (action === 'fetch_yt_meta') {
      const id = data.yt_id || (String(data.url || '').match(/(?:v=|youtu\.be\/|embed\/)([\w-]{11})/) || [])[1];
      if (!id) return ok({ meta: null });
      try {
        const m = await (await fetch(`https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=${id}&format=json`)).json();
        return ok({ meta: { yt_id: id, title: m.title || '', author: m.author_name || '' } });
      } catch { return ok({ meta: { yt_id: id, title: '', author: '' } }); }   // YouTube may block the browser call
    }
    if (action === 'support_mark_read') {
      await mergeRows('support_messages', { student_code: data.student_code, sender: 'student' }, { read: '1' });
      return ok({});
    }
    if (action === 'send_notification') return ok({ emailed: false });           // no mail server any more
    if (action === 'mark_attendance_bulk') {
      for (const r of data.records || []) {
        const id = `${data.class_id}:${r.student_code}`;
        await putRecord('attendance', { id, class_id: data.class_id, student_code: r.student_code,
          status: r.status || 'absent', notes: r.notes || '', marked_by: 'TUTOR', marked_at: nowIso() }, true);
      }
      return ok({ marked: (data.records || []).length });
    }
    if (action === 'save_whiteboard') {
      const updated_at = nowIso();
      await putRecord('whiteboards', { id: `${data.session_id}:${data.question_idx}`, session_id: data.session_id,
        question_idx: data.question_idx, scene_json: data.scene_json, updated_at }, true);
      return ok({ updated_at });
    }
    if (action === 'upload_recording') {
      const patch = { status: 'done' };
      if (data.yt_url) {
        const id = (String(data.yt_url).match(/(?:v=|youtu\.be\/|embed\/|live\/)([\w-]{11})/) || [])[1];
        if (!id) return fail('Could not parse YouTube ID from URL');
        patch.recording_yt_id = id;
      }
      if (data.notes !== undefined) patch.notes = str(data.notes);
      await mergeRows('classes', { id: data.class_id }, patch);
      return ok({});
    }

    const notify = action === 'notify_and_update';
    const op = notify ? 'update' : action;
    const patch = notify ? (data.patch || {}) : data;

    if (table === 'students' && op === 'update' && id_value === getUser()?.code && data.name)
      return ok({ name: await rpc('set_my_name', { p_name: str(data.name) }) });
    if (table === 'students') return fail('Student accounts are managed through sign-up.', 403);
    if (table === 'wallet') {
      const u = getUser(), tutor = u?.role === 'tutor', type = str(patch.type).toLowerCase(), amount = Number(patch.amount);
      if (op === 'insert') {
        if (tutor && str(patch.status).toLowerCase() === 'confirmed' && ['recharge', 'scholarship', 'refund'].includes(type))
          return ok({ balance: await rpc('tutor_credit', { p_code: patch.student_code, p_amount: amount, p_kind: type, p_reason: patch.reason || '' }) });
        if (!tutor && (patch.student_code !== u?.code || str(patch.status).toLowerCase() === 'confirmed'))
          return fail('Students can only file pending requests.', 403);
        if (type === 'debit') return fail('Debits happen when you buy something.', 403);
        return ok({ id: await putRecord('wallet_requests', { ...patch, status: str(patch.status) || 'pending' }) });
      }
      if (op === 'update') {                                   // tutor settles a pending request
        await rpc('settle_request', { p_id: str(id_value), p_status: str(patch.status).toLowerCase(), p_amount: Number(patch.amount) || null });
        return ok({ updated: 1 });
      }
      return fail('Wallet rows cannot be deleted.', 403);
    }

    if (op === 'insert') return ok({ id: await putRecord(table, patch) });
    if (!COL.test(String(id_field || ''))) return fail('id_field required.');
    if (op === 'update') return ok({ updated: await mergeRows(table, { [id_field]: id_value }, patch) });
    if (op === 'delete') {
      const del = await rest('DELETE', `/records?tbl=eq.${enc(table)}&data->>${id_field}=eq.${enc(id_value)}`, { prefer: 'return=representation' });
      return ok({ deleted: del.length });
    }
    return fail('Unknown action: ' + action);
  }

  async function handle(url, init) {
    try {
      const u = new URL(url);
      if (!init || !init.method || init.method === 'GET') return await read(u.searchParams.get('sheet') || '', Object.fromEntries(u.searchParams));
      return await write(JSON.parse(init.body || '{}'));
    } catch (e) { return fail(e.message || 'Request failed.'); }
  }

  // Sign-out for signOut() in shared.js; also used by logout buttons.
  async function signOutNeon() { try { await authCall('/sign-out', {}); } catch { } jwt = ''; jwtExp = 0; }

  // Paid content: fetch the item's key from Neon, decrypt vault/<id>.enc, return text.
  async function openVault(itemId) {
    const key = await rpc('get_key', { p_item: itemId });
    if (!key) throw new Error('You do not own this item yet.');
    const raw = Uint8Array.from(atob(key), c => c.charCodeAt(0));
    const blob = new Uint8Array(await (await fetch((window.STS_ROOT_PREFIX || '') + 'vault/' + itemId + '.enc')).arrayBuffer());
    const k = await crypto.subtle.importKey('raw', raw, 'AES-GCM', false, ['decrypt']);
    const plain = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: blob.slice(0, 12), additionalData: new TextEncoder().encode(itemId) }, k, blob.slice(12));
    return new TextDecoder().decode(plain);
  }

  // All packs whose id starts with `prefix` that the signed-in user can decrypt, parsed with `parse`.
  // One RPC for the keys; vault files are plain static files (browser-cached).
  const packCache = {};
  async function loadPacks(parse, prefix) {
    if (!DATA) return [];
    try {
      if (!packCache._keys) packCache._keys = rpc('my_keys');
      const keys = (await packCache._keys).filter(k => k.item_id.startsWith(prefix));
      const parts = await Promise.all(keys.map(async k => {
        if (!packCache[k.item_id]) packCache[k.item_id] = (async () => {
          const blob = new Uint8Array(await (await fetch((window.STS_ROOT_PREFIX || '') + 'vault/' + k.item_id + '.enc')).arrayBuffer());
          const ck = await crypto.subtle.importKey('raw', Uint8Array.from(atob(k.key_b64), c => c.charCodeAt(0)), 'AES-GCM', false, ['decrypt']);
          const plain = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: blob.slice(0, 12),
            additionalData: new TextEncoder().encode(k.item_id) }, ck, blob.slice(12));
          return parse(new TextDecoder().decode(plain));
        })();
        try { return await packCache[k.item_id]; } catch (e) { console.warn('pack', k.item_id, e.message); return []; }
      }));
      return parts.flat();
    } catch (e) { console.warn('loadPacks:', e.message); return []; }
  }

  // Forget which packs this account can open: call after a purchase, then load the questions again.
  const resetPacks = () => { delete packCache._keys; };

  // Tutor edits from tutor-content.html (table cms_content). RLS returns only rows the caller
  // may read, so paid questions reach owners only. Each row: { id, access, hidden, data }.
  const cmsCache = {};
  function cmsRows(kind, fresh) {
    if (!DATA) return Promise.resolve([]);
    if (fresh || !cmsCache[kind]) cmsCache[kind] = rest('GET', `/cms_content?select=id,access,pack,hidden,data,updated_at&kind=eq.${enc(kind)}&order=updated_at`)
      .catch(e => { console.warn('cms:', e.message); delete cmsCache[kind]; return []; });
    return cmsCache[kind];
  }
  // Apply cms rows over a list of TSV rows: same id replaces, hidden removes, new ids append.
  function applyCms(rows, cms, filter) {
    const byId = new Map(rows.map(r => [r.id, r]));
    for (const c of cms) {
      if (c.hidden) { byId.delete(c.id); continue; }
      const d = strRow({ ...c.data, id: c.id });
      if (!filter || filter(d)) byId.set(c.id, d); else byId.delete(c.id);
    }
    return [...byId.values()];
  }

  window.NeonShim = { handle, rpc, rest, signOut: signOutNeon, openVault, loadPacks, resetPacks, token, cmsRows, applyCms };
})();
