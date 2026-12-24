'use strict';

const API_BASE = window.STS_API_BASE || 'http://localhost:3001/api';

(function registerServiceWorker() {
  const scriptEl = document.currentScript;
  const rawSrc = scriptEl?.getAttribute('src') || 'app/shared.js';
  const rootPrefix = rawSrc.replace(/app\/shared\.js$/, '');
  window.STS_ROOT_PREFIX = rootPrefix;
  if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register(rootPrefix + 'sw.js', { scope: rootPrefix || './' }).catch(() => {});
    });
  }
})();

let _deferredInstallPrompt = null;
window.addEventListener('beforeinstallprompt', (e) => {
  e.preventDefault();
  _deferredInstallPrompt = e;
  document.getElementById('nav-install-btn')?.classList.remove('hidden');
});
window.addEventListener('appinstalled', () => { _deferredInstallPrompt = null; });
async function promptInstall() {
  if (!_deferredInstallPrompt) return;
  _deferredInstallPrompt.prompt();
  await _deferredInstallPrompt.userChoice;
  _deferredInstallPrompt = null;
  document.getElementById('nav-install-btn')?.classList.add('hidden');
}

const PRICES = Object.assign({
  group: 999, together: 799, one_on_one: 2500,
  mock: 499, member_lectures: 1999, drills: 1499, trial: 0,
}, window.STS_PRICES || {});

function fmtPrice(n) { return Number(n).toLocaleString('en-IN'); }
function priceStr(key) { return '₹' + fmtPrice(PRICES[key] ?? key); }

function applyPrices(root = document) {
  root.querySelectorAll('[data-price]').forEach(el => {
    el.textContent = priceStr(el.getAttribute('data-price'));
  });
  root.querySelectorAll('[data-price-raw]').forEach(el => {
    const v = PRICES[el.getAttribute('data-price-raw')];
    if (v == null) return;
    if ('value' in el) el.value = v; else el.textContent = v;
  });
  root.querySelectorAll('[data-price-label]').forEach(el => {
    if (el.dataset.pricedone) return;
    el.textContent = `${el.textContent.trim()} — ${priceStr(el.getAttribute('data-price-label'))}`;
    el.dataset.pricedone = '1';
  });
}
document.addEventListener('DOMContentLoaded', () => applyPrices());
window.PRICES = PRICES;
window.fmtPrice = fmtPrice;
window.priceStr = priceStr;
window.applyPrices = applyPrices;

const Auth = (() => {
  const KEY = 'sts_user';
  function get() { try { return JSON.parse(localStorage.getItem(KEY)); } catch { return null; } }
  function set(user) { localStorage.setItem(KEY, JSON.stringify(user)); }
  function clear()   { localStorage.removeItem(KEY); try { localStorage.removeItem('sts_token'); } catch {} }
  function tier()    { const u = get(); if (!u) return 'guest'; return u.tier || 'student'; }
  function isGuest()   { return !get(); }
  function isStudent() { const t = tier(); return t === 'student' || t === 'paid'; }
  function isPaid()    { return tier() === 'paid'; }
  function isTutor()   { return get()?.role === 'tutor'; }
  return { get, set, clear, tier, isGuest, isStudent, isPaid, isTutor };
})();

function _sheetsConfigured() {
  return !!(window.STS_SHEETS_URL || localStorage.getItem('sts_webapp_url'));
}
const _NO_BACKEND = 'No Node backend in Sheets mode';
const API = {
  async post(path, body) {
    if (_sheetsConfigured()) throw new Error(_NO_BACKEND);
    const r = await fetch(`${API_BASE}${path}`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body)
    });
    return r.json();
  },
  async get(path) {
    if (_sheetsConfigured()) throw new Error(_NO_BACKEND);
    const r = await fetch(`${API_BASE}${path}`);
    return r.json();
  },
  async patch(path, body) {
    if (_sheetsConfigured()) throw new Error(_NO_BACKEND);
    const r = await fetch(`${API_BASE}${path}`, {
      method: 'PATCH', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body)
    });
    return r.json();
  }
};

const PENDING_KEY = 'sts_pending';
function pendingQueue() { try { return JSON.parse(localStorage.getItem(PENDING_KEY)) || []; } catch { return []; } }
function pendingEnqueue(item) {
  const q = pendingQueue();
  const record = { ...item, _ts: Date.now(), _id: (crypto.randomUUID?.() || Math.random().toString(36).slice(2)) };
  q.push(record);
  localStorage.setItem(PENDING_KEY, JSON.stringify(q));
  _tryFlush();
}

function _newId(prefix) { return prefix + Date.now().toString() + Math.random().toString(36).slice(2, 6); }

const PENDING_TYPE_MAP = {
  response: item => ({ action:'insert', sheet:'responses', data: {
    id: _newId('RSP'), student_code:item.student_code, question_id:item.question_id,
    domain:item.domain, skill:item.skill, correct:item.correct, mode:item.mode, timestamp:item.timestamp,
    attempt_id: item.attempt_id || '', chosen_answer: item.chosen_answer || '',
  }}),
  wallet_debit: item => ({ action:'insert', sheet:'wallet', data: {
    id: _newId('WL'), student_code:item.student_code, type:'debit', amount:item.amount,
    reason:item.reason, timestamp: new Date().toISOString(), status:'confirmed',
  }}),
  recharge_request: item => ({ action:'insert', sheet:'wallet', data: {
    id: _newId('WL'), student_code:item.student_code, type:'recharge_request', amount:item.amount || '',
    reason: item.reference ? `UPI payment, ref ${item.reference}` : 'Recharge requested by student',
    timestamp: new Date().toISOString(), status:'pending',
  }}),
  scholarship_request: item => ({ action:'insert', sheet:'wallet', data: {
    id: _newId('WL'), student_code:item.student_code, type:'scholarship', amount:'',
    reason:'Scholarship requested by student', timestamp: new Date().toISOString(), status:'pending',
  }}),
  wallet_approve: item => ({ action:'update', sheet:'wallet',
    data: item.amount > 0 ? { status:'confirmed', amount:item.amount } : { status:'confirmed' },
    extra:{ id_field:'id', id_value:item.ledger_id } }),
  wallet_decline: item => ({ action:'update', sheet:'wallet', data:{ status:'declined' },
    extra:{ id_field:'id', id_value:item.ledger_id } }),
  recording_upload: item => ({ action:'upload_recording', sheet:'classes',
    data:{ class_id:item.class_id, yt_url:item.yt_id, notes:item.notes } }),
  create_class: item => (item.data ? { action:'insert', sheet:'classes', data: item.data } : null),
  block_slot: item => ({ action:'insert', sheet:'availability', data: {
    id: _newId('AV'), day_of_week:item.day, date:'', time_start:item.time, time_end:'', status:'blocked', class_id:'',
  }}),
  grade_entry: item => ({ action:'insert', sheet:'grades', data: {
    id: _newId('GRD'), student_code:item.student_code, label:item.label, score:item.score,
    score_max:'', domain_breakdown:'', notes:item.notes || '', date:item.date, graded_by:'TUTOR',
  }}),
  attendance: item => ({ action:'insert', sheet:'attendance', data: {
    id: _newId('ATT'), class_id:item.class_id, student_code:item.student_code, status:item.status,
    marked_by:'TUTOR', marked_at: new Date().toISOString(), notes:item.notes || '',
  }}),
  booking_request: item => ({ action:'insert', sheet:'bookings', data: {
    id: _newId('BK'), kind:'booking', student_code: Auth.get()?.code || '', class_type:item.class_type,
    slot:item.slot, cost:item.cost, class_id:'', status:'pending', timestamp: new Date().toISOString(),
  }}),
  join_request: item => ({ action:'insert', sheet:'bookings', data: {
    id: _newId('BK'), kind:'join', student_code: Auth.get()?.code || '', class_type:'', slot:'',
    cost:'', class_id:item.class_id, status:'pending', timestamp: new Date().toISOString(),
  }}),
  together_answer: item => ({ action:'insert', sheet:'together_answers', data: {
    id: _newId('TA'), session_id:item.session_id, student_code:item.student_code,
    question_idx:item.question_idx, answer:item.answer, correct:item.correct ? 1 : 0,
    timestamp: new Date().toISOString(),
  }}),
};

let _flushing = false;
let _flushAgain = false;

function _settleQueue(processedIds, failedIds) {
  const now = pendingQueue().filter(i => !processedIds.has(i._id) || failedIds.has(i._id));
  if (now.length) localStorage.setItem(PENDING_KEY, JSON.stringify(now));
  else localStorage.removeItem(PENDING_KEY);
}

async function _tryFlush() {
  if (_flushing) { _flushAgain = true; return; }
  const sheetsUrl = window.STS_SHEETS_URL || localStorage.getItem('sts_webapp_url') || '';

  _flushing = true;
  try {
    do {
      _flushAgain = false;
      const q = pendingQueue();
      if (!q.length) break;

      if (sheetsUrl) {
        const processedIds = new Set(q.map(i => i._id));
        const failedIds = new Set();
        for (const item of q) {
          const req = item.action ? item : (PENDING_TYPE_MAP[item.type]?.(item) || null);
          if (!req) { failedIds.add(item._id); continue; }
          try {
            const flushBody = { action: req.action, sheet: req.sheet, data: req.data, ...(req.extra || {}) };
            const k = (typeof tutorKey === 'function') ? tutorKey() : '';
            if (k) flushBody.tutor_key = k;
            const r = await fetch(sheetsUrl, {
              method: 'POST',
              body: JSON.stringify(flushBody),
            });
            const json = await r.json();
            if (!json || json.ok === false) failedIds.add(item._id);
          } catch { failedIds.add(item._id); }
        }
        _settleQueue(processedIds, failedIds);
        if (failedIds.size) break;
        continue;
      }

      try {
        const res = await API.post('/flush', { items: q });
        if (res.ok) _settleQueue(new Set(q.map(i => i._id)), new Set());
        else break;
      } catch { break; }
    } while (_flushAgain);
  } finally {
    _flushing = false;
  }
}

function localDate(d = new Date()) {
  const p = n => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}
function displayDate(iso) {
  if (!iso) return '';
  const d = new Date(iso);
  return isNaN(d) ? String(iso).slice(0, 10) : localDate(d);
}

function localDatePlus(days, from = new Date()) {
  const d = new Date(from);
  d.setDate(d.getDate() + days);
  return localDate(d);
}

const _tsvCache = {};
const _tsvInflight = {};
function parseTSV(text) {
  const lines = text.trim().split('\n');
  if (lines.length < 2) return [];
  const headers = lines[0].split('\t').map(h => h.trim());
  return lines.slice(1).filter(l => l.trim()).map(line => {
    const vals = line.split('\t');
    const obj = {};
    headers.forEach((h, i) => { obj[h] = (vals[i] ?? '').trim(); });
    return obj;
  });
}
function markFailed(arr) {
  Object.defineProperty(arr, 'failed', { value: true, enumerable: false, configurable: true });
  return arr;
}
function loadFailed(rows) { return !!(rows && rows.failed); }

async function loadTSV(p) {
  if (_tsvCache[p]) return _tsvCache[p];
  if (_tsvInflight[p]) return _tsvInflight[p];
  _tsvInflight[p] = (async () => {
    try {
      const r = await fetch(p);
      if (!r.ok) throw new Error(`TSV load failed: ${p}`);
      const data = parseTSV(await r.text());
      _tsvCache[p] = data;
      return data;
    } catch (e) {
      console.warn('loadTSV:', e.message);
      return markFailed([]);
    } finally {
      delete _tsvInflight[p];
    }
  })();
  return _tsvInflight[p];
}

function invalidateTSV(path) {
  if (path) {
    delete _tsvCache[path];
    const key = SHEET_KEY_MAP?.[path];
    if (key) {
      const prefix = '__sheets_' + key;
      Object.keys(_tsvCache)
        .filter(k => k === prefix || k.startsWith(prefix + '&'))
        .forEach(k => { delete _tsvCache[k]; _persistClear(k); });
      _persistClear(prefix);
    }
  } else {
    Object.keys(_tsvCache).forEach(k => delete _tsvCache[k]);
    _persistClear();
  }
}

window.QUESTION_REGISTRY = window.QUESTION_REGISTRY || {};
function registerQuestions(questions) {
  questions.forEach(q => { if (q.id) window.QUESTION_REGISTRY[q.id] = q; });
}
async function loadQbankTSVs(opts = {}) {
  try {
    const filter = {};
    if (opts.domain) filter.domain = opts.domain;
    if (opts.skill)  filter.skill  = opts.skill;
    const rows = await loadTSV('data/qbank/questions.tsv', Object.keys(filter).length ? { filter } : undefined);
    if (loadFailed(rows)) { console.warn('loadQbankTSVs: question bank unavailable'); return false; }
    registerQuestions(rows);
    // Paid packs the signed-in user owns (or is renting) are decrypted and merged in.
    if (window.NeonShim && !Auth.isGuest()) {
      const extra = (await window.NeonShim.loadPacks(parseTSV, 'qb-'))
        .filter(q => (!opts.domain || q.domain === opts.domain) && (!opts.skill || q.skill === opts.skill));
      registerQuestions(extra);
      // In-site edits (tutor-content.html): replace by id, drop hidden, add new.
      const cms = await window.NeonShim.cmsRows('question');
      const match = q => (!opts.domain || q.domain === opts.domain) && (!opts.skill || q.skill === opts.skill);
      cms.forEach(c => { if (c.hidden) delete window.QUESTION_REGISTRY[c.id]; });
      registerQuestions(window.NeonShim.applyCms([], cms.filter(c => !c.hidden), match));
    }
    return true;
  } catch (e) { console.warn('loadQbankTSVs:', e); return false; }
}
function allQuestions() { return Object.values(window.QUESTION_REGISTRY); }

function seededShuffle(arr, seed) {
  const a = [...arr]; let s = seed;
  for (let i = a.length - 1; i > 0; i--) {
    s = (s * 1664525 + 1013904223) & 0xffffffff;
    const j = Math.abs(s) % (i + 1);
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

function selectQuestions(opts = {}) {
  const seed = opts.seed ?? Math.random() * 1e9;
  let pool = allQuestions();
  if (opts.domain)     pool = pool.filter(q => q.domain === opts.domain);
  if (opts.skill)      pool = pool.filter(q => q.skill === opts.skill);
  if (opts.difficulty) pool = pool.filter(q => q.difficulty === opts.difficulty);
  if (opts.type)        pool = pool.filter(q => q.type === opts.type);
  if (opts.difficulties?.length) pool = pool.filter(q => opts.difficulties.includes(q.difficulty));
  if (opts.ids?.length) pool = pool.filter(q => opts.ids.includes(q.id));
  if (opts.exclude_ids?.length) pool = pool.filter(q => !opts.exclude_ids.includes(q.id));
  // a fixed list of ids (a tutor's quiz) keeps its own order, so the tutor and every student see the
  // same question N; everything else is shuffled
  if (opts.ids?.length && opts.seed == null) {
    const pos = new Map(opts.ids.map((id, i) => [id, i]));
    pool.sort((x, y) => pos.get(x.id) - pos.get(y.id));
  } else {
    pool = seededShuffle(pool, seed);
  }

  if (opts.count && opts.gridRatio != null) {
    const grid = pool.filter(q => q.type === 'grid');
    const rest = pool.filter(q => q.type !== 'grid');
    let wantGrid = Math.min(Math.round(opts.count * opts.gridRatio), grid.length);
    let wantRest = Math.min(opts.count - wantGrid, rest.length);
    wantGrid = Math.min(opts.count - wantRest, grid.length);
    return seededShuffle(grid.slice(0, wantGrid).concat(rest.slice(0, wantRest)), seed);
  }

  if (opts.count) pool = pool.slice(0, opts.count);
  return pool;
}

function buildAdaptiveSet(progressRows, count = 12) {
  const weak = progressRows
    .filter(r => parseInt(r.attempts) >= 3 && (parseInt(r.correct) / parseInt(r.attempts)) < 0.65)
    .sort((a, b) => (parseInt(a.correct)/parseInt(a.attempts)) - (parseInt(b.correct)/parseInt(b.attempts)));
  if (!weak.length) return selectQuestions({ count });
  const today = localDate().replace(/-/g,'');
  const seed = parseInt(today) + (Auth.get()?.code?.charCodeAt(0) ?? 0);
  const skills = weak.map(r => r.skill);
  let pool = [];
  skills.forEach(skill => pool.push(...selectQuestions({ skill, count: Math.ceil(count / skills.length), seed })));
  return seededShuffle(pool, seed).slice(0, count);
}

function _largestRemainderSplit(total, weights) {
  const keys = Object.keys(weights);
  const sumW = keys.reduce((s, k) => s + weights[k], 0);
  const raw = keys.map(k => ({ k, val: total * weights[k] / sumW }));
  const floors = raw.map(r => ({ k: r.k, floor: Math.floor(r.val), rem: r.val - Math.floor(r.val) }));
  let remaining = total - floors.reduce((s, f) => s + f.floor, 0);
  floors.sort((a, b) => b.rem - a.rem);
  const result = {};
  floors.forEach(f => { result[f.k] = f.floor; });
  for (let i = 0; i < remaining; i++) result[floors[i % floors.length].k]++;
  return result;
}

function buildMockModule(pool, count, domainWeights, difficultyWeights, usedIds, seed) {
  const domainCounts = _largestRemainderSplit(count, domainWeights);
  const picked = [];
  Object.entries(domainCounts).forEach(([domain, dCount]) => {
    if (!dCount) return;
    const diffCounts = _largestRemainderSplit(dCount, difficultyWeights);
    Object.entries(diffCounts).forEach(([difficulty, n]) => {
      if (!n) return;
      let cellPool = pool.filter(q => q.domain === domain && q.difficulty === difficulty && !usedIds.has(q.id));
      cellPool = seededShuffle(cellPool, seed + domain.length * 7 + difficulty.length * 13 + n);
      const chosen = cellPool.slice(0, n);
      chosen.forEach(q => usedIds.add(q.id));
      picked.push(...chosen);
    });
  });
  return picked;
}

const MOCK_DOMAIN_WEIGHTS = { algebra: 0.35, advanced_math: 0.35, geometry: 0.15, psda: 0.15 };

function buildMockModule1(seed = Math.floor(Math.random() * 1e9)) {
  const pool = allQuestions().filter(q => q.mock_eligible === '1');
  const m1DiffWeights = { easy: 0.30, medium: 0.50, hard: 0.20 };
  const usedIds = new Set();
  const module1 = buildMockModule(pool, 22, MOCK_DOMAIN_WEIGHTS, m1DiffWeights, usedIds, seed);
  return { module1: seededShuffle(module1, seed + 2), pool, usedIds, seed };
}

function buildMockModule2(pool, usedIds, seed, m1Score) {
  const harder = m1Score >= 0.6;
  const m2DiffWeights = harder
    ? { medium: 0.40, hard: 0.60 }
    : { easy: 0.35, medium: 0.55, hard: 0.10 };
  const module2 = buildMockModule(pool, 22, MOCK_DOMAIN_WEIGHTS, m2DiffWeights, usedIds, seed + 1);
  return { module2: seededShuffle(module2, seed + 3), harder };
}

function recordResponse(questionId, domain, skill, correct, mode, attemptId, chosenAnswer) {
  const user = Auth.get();
  const payload = { type:'response', student_code: user?.code ?? 'guest', question_id: questionId, domain, skill, correct: correct ? 1 : 0, mode, timestamp: new Date().toISOString(), attempt_id: attemptId || '', chosen_answer: chosenAnswer ?? '' };
  _updateProgressCache(skill, domain, correct);
  if (user?.code && user.code !== 'guest') {
    API.post('/responses', payload).catch(() => pendingEnqueue(payload));
  }
}
function _updateProgressCache(skill, domain, correct) {
  const KEY = 'sts_progress';
  let p; try { p = JSON.parse(localStorage.getItem(KEY)) || {}; } catch { p = {}; }
  if (!p[skill]) p[skill] = { attempts:0, correct:0, domain };
  p[skill].attempts++;
  if (correct) p[skill].correct++;
  localStorage.setItem(KEY, JSON.stringify(p));
}
function getProgressCache() { try { return JSON.parse(localStorage.getItem('sts_progress')) || {}; } catch { return {}; } }

// Rebuild the local progress cache from the answers saved on the server, so it follows the
// student between devices. Keeps the local copy if the server has nothing or can't be reached.
async function syncProgress() {
  const user = Auth.get();
  if (!user?.code || user.code === 'guest') return getProgressCache();
  const rows = await window.loadTSV('data/responses.tsv', { filter: { student_code: user.code }, fresh: true });
  const waiting = pendingQueue().filter(i => i.type === 'response');
  const all = [...rows, ...waiting].filter(r => r.student_code === user.code && r.skill);
  if (loadFailed(rows) || !all.length) return getProgressCache();
  const p = {};
  all.forEach(r => {
    if (!p[r.skill]) p[r.skill] = { attempts: 0, correct: 0, domain: r.domain };
    p[r.skill].attempts++;
    if (String(r.correct) === '1') p[r.skill].correct++;
  });
  localStorage.setItem('sts_progress', JSON.stringify(p));
  return p;
}

let _walletOptimisticDelta = 0;
async function getWalletBalance() {
  const user = Auth.get();
  if (!user?.code || user.code === 'guest') return 0;
  try {
    const ledger = await loadTSV('data/wallet_ledger.tsv', { filter: { student_code: user.code } });
    const base = ledger
      .filter(r => r.student_code === user.code && r.status === 'confirmed')
      .reduce((sum, row) => {
        if (row.type === 'recharge' || row.type === 'recharge_request' || row.type === 'scholarship' || row.type === 'refund') return sum + Number(row.amount || 0);
        if (row.type === 'debit') return sum - Number(row.amount || 0);
        return sum;
      }, 0);
    return base + _walletOptimisticDelta;
  } catch { return _walletOptimisticDelta; }
}
const STS_SKILL_LABELS = {
  linear_eq_1var:'Linear equations (one variable)', linear_eq_2var:'Linear equations (two variables)',
  linear_func:'Linear functions', linear_ineq:'Linear inequalities',
  linear_models:'Linear models', linear_word:'Linear word problems',
  systems_linear:'Systems of linear equations', systems_ineq:'Systems of inequalities',
  abs_value:'Absolute value',
  equiv_expr:'Equivalent expressions', func_notation:'Function notation',
  func_transform:'Function transformations', nonlinear_functions:'Nonlinear functions',
  quadratic_eq:'Quadratic equations', quadratic_func:'Quadratic functions',
  poly_func:'Polynomial functions', poly_zeros:'Polynomial zeros',
  exp_func:'Exponential functions', radical_eq:'Radical equations',
  rational_eq:'Rational equations', rational_expr:'Rational expressions',
  rational_exponents:'Rational exponents', complex_nums:'Complex numbers',
  systems_nonlinear:'Nonlinear systems',
  area_volume:'Area & volume', circles:'Circles', circles_eq:'Equations of circles',
  coord_geo:'Coordinate geometry', lines_angles:'Lines & angles',
  right_triangles:'Right triangles', triangles:'Triangles',
  trig_basic:'Trigonometry', trig_advanced:'Advanced trigonometry',
  ratios_rates:'Ratios & rates', percentages:'Percentages', unit_conv:'Unit conversion',
  one_var_stats:'One-variable statistics', two_var_data:'Two-variable data',
  two_way_tables:'Two-way tables', probability:'Probability',
  scatterplots:'Scatterplots', stat_inference:'Statistical inference',
  weighted_avg:'Weighted averages',
};
const skillLabel = s => STS_SKILL_LABELS[s] || String(s || '').replace(/_/g, ' ');
const escText = v => String(v ?? '').replace(/[&<>"']/g, c => ({ '&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;' }[c]));
// Accounts made without a name carry the email address as the name: never greet anyone with it.
function firstName(user) {
  const n = String(user?.name || '').trim();
  return !n || n.includes('@') ? '' : n.split(/\s+/)[0];
}

// Ask the server what this account owns now (a purchase or a tutor's grant changes the tier).
async function refreshMe() {
  const user = Auth.get();
  if (!user?.code || user.role === 'tutor' || !window.NeonShim) return user;
  try {
    const me = await window.NeonShim.rpc('me');
    if (me?.code === user.code) Auth.set({ ...user, name: me.name, tier: me.tier });
  } catch { }
  return Auth.get();
}

// Buy one catalog item from the wallet. The database sets the price and refuses if the balance is short.
// Resolves true only once the purchase is saved.
let _buying = false;
async function buyItem(item, title, note) {
  if (_buying) return false;
  if (!Auth.get()?.code) { window.location.href = 'login.html'; return false; }
  _buying = true;
  try {
    invalidateTSV('data/wallet_ledger.tsv');
    const price = PRICES[item], balance = await getWalletBalance();
    if (balance < price) {
      const go = await uiConfirm({ title: `${title}: ₹${fmtPrice(price)}`,
        body: `Your balance is ₹${fmtPrice(balance)}. Top up at least ₹${fmtPrice(price - balance)}, then come back here to buy it.`, okLabel: 'Top up wallet' });
      if (go) openRecharge();
      return false;
    }
    if (!await uiConfirm({ title: `Buy ${title}?`, body: `₹${fmtPrice(price)} will be taken from your wallet. You will have ₹${fmtPrice(balance - price)} left.${note ? '\n\n' + note : ''}`, okLabel: `Pay ₹${fmtPrice(price)}` })) return false;
    const res = await sheetsPost('spend', null, { item });
    invalidateTSV('data/wallet_ledger.tsv');
    if (!res?.ok && !/already owned/.test(res?.error || '')) {
      toast(`Not bought: ${res?.error || 'connection problem'}. Check your balance before trying again.`, 'error', 7000);
      return false;
    }
    window.NeonShim?.resetPacks();
    await refreshMe();
    return true;
  } finally { _buying = false; }
}

// Lessons = data/lecture-plan.tsv (topic, note, practice) + the video once it is published from Blano.
// Matched by Blano lecture id; ready lectures in the same course that are not in the plan are added.
// Members drill the exact skill; everyone else gets the free set for that domain.
const FREE_SET = { algebra: [22, 35], advanced_math: [18, 35], geometry: [14, 25], psda: [15, 25] };
function practiceLink(domain, skill) {
  if (Auth.isPaid() && skill) return `quiz.html?mode=drill&skill=${skill}&domain=${domain}&count=10`;
  const [n, min] = FREE_SET[domain] || [];
  return n ? `quiz.html?mode=sectional&domain=${domain}&count=${n}&timed=1&minutes=${min}` : 'practice.html';
}
const BLANO_SEARCH = 'https://zeffiroh.github.io/blano/api/v1/search.json';
const BLANO_COURSE = 'crs_sat_math';
let _blano = null;
function blanoLectures() {
  return _blano ||= fetch(BLANO_SEARCH, { signal: AbortSignal.timeout?.(6000) })
    .then(r => r.ok ? r.json() : { lectures: [] })
    .then(j => (j.lectures || []).filter(l => l.courseId === BLANO_COURSE).map(l => ({
      id: l.lectureId, title: l.title, summary: l.summary || '', series: l.seriesId,
      yt_id: (String(l.video || '').match(/(?:v=|youtu\.be\/)([\w-]{11})/) || [])[1] || '' })))
    .catch(() => []);
}
async function loadLessons() {
  const [plan, videos] = await Promise.all([loadTSV('data/lecture-plan.tsv'), blanoLectures()]);
  const byId = new Map(videos.map(v => [v.id, v]));
  const lessons = plan.map(p => ({ ...p, skills: [p.skill, ...p.more_skills.split(',')].filter(Boolean), yt_id: byId.get(p.id)?.yt_id || '' }));
  const known = new Set(plan.map(p => p.id));
  const extra = videos.filter(v => v.yt_id && !known.has(v.id) && v.series !== 'pl_sat_site')
    .map(v => ({ ...v, domain: v.series.replace('pl_sat_', ''), skill: '', skills: [], note: '', order: '99' }));
  return [...lessons, ...extra];
}

function _dialog({ title, body, fieldLabel, value, okLabel, danger, withInput }) {
  return new Promise(resolve => {
    const el = document.createElement('div');
    el.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,.35);z-index:999;'
      + 'display:flex;align-items:center;justify-content:center;';
    el.innerHTML = `
      <div role="dialog" aria-modal="true" aria-label="${title}"
        style="background:var(--paper);border-radius:14px;padding:28px;max-width:420px;width:90%;box-shadow:var(--shadow-md);">
        <h3 style="margin-bottom:6px;">${title}</h3>
        ${body ? `<p style="font-size:13px;color:var(--ink-2);margin-bottom:18px;white-space:pre-line;">${body}</p>` : ''}
        ${withInput ? `
          <label class="text-xs text-muted" for="sts-dialog-input">${fieldLabel || ''}</label>
          <input id="sts-dialog-input" type="text" autocomplete="off"
            style="width:100%;padding:10px 12px;border:1px solid var(--border);border-radius:8px;margin:6px 0 20px;font-size:15px;">` : ''}
        <div style="display:flex;gap:10px;">
          <button class="btn ${danger ? 'btn--danger' : 'btn--primary'}" data-ok>${okLabel || 'OK'}</button>
          <button class="btn btn--outline" data-cancel>Cancel</button>
        </div>
      </div>`;

    const input = el.querySelector('#sts-dialog-input');
    if (input) input.value = value ?? '';

    let done = false;
    const finish = (result) => {
      if (done) return;
      done = true;
      document.removeEventListener('keydown', onKey);
      el.remove();
      resolve(result);
    };
    const accept = () => finish(withInput ? (input.value.trim() || null) : true);
    const cancel = () => finish(withInput ? null : false);

    const onKey = (e) => {
      if (e.key === 'Escape') { e.preventDefault(); cancel(); }
      else if (e.key === 'Enter' && withInput) { e.preventDefault(); accept(); }
    };

    el.querySelector('[data-ok]').onclick = accept;
    el.querySelector('[data-cancel]').onclick = cancel;
    el.addEventListener('click', (e) => { if (e.target === el) cancel(); });
    document.addEventListener('keydown', onKey);

    document.body.appendChild(el);
    setTimeout(() => (input || el.querySelector('[data-ok]')).focus(), 50);
  });
}

const uiPrompt  = (opts) => _dialog({ ...opts, withInput: true });
const uiConfirm = (opts) => _dialog({ ...opts, withInput: false });

// Session types an active scholarship makes free for this student (the database applies the same rule).
async function scholarshipTypes() {
  const user = Auth.get();
  if (!user?.code) return new Set();
  const rows = await window.loadTSV('data/scholarships.tsv', { filter: { student_code: user.code } });
  return new Set(rows.filter(s => s.active === '1' && (!s.expires || s.expires >= localDate()))
    .flatMap(s => (s.session_types || '').split(',').map(t => t.trim())).filter(Boolean));
}

// One scholarship request at a time, wherever the button is.
async function askScholarship() {
  const user = Auth.get();
  if (!user?.code) { window.location.href = 'login.html'; return; }
  const rows = await window.loadTSV('data/wallet_ledger.tsv', { filter: { student_code: user.code }, fresh: true });
  if (rows.some(r => r.type === 'scholarship' && r.status === 'pending')) { toast('You already have a scholarship request waiting for your tutor.'); return; }
  if (!await uiConfirm({ title: 'Ask for a scholarship?', body: 'Your tutor sees the request and decides the amount. If approved, it is added to your wallet.', okLabel: 'Send request' })) return;
  const res = await sheetsPost('insert', 'wallet', { id: _newId('WL'), student_code: user.code, type: 'scholarship', amount: '',
    reason: 'Scholarship requested by student', timestamp: new Date().toISOString(), status: 'pending' });
  if (!res?.ok) { toast(`Not sent: ${res?.error || 'connection problem'}.`, 'error'); return; }
  invalidateTSV('data/wallet_ledger.tsv');
  toast('Request sent to your tutor.', 'success');
  return true;
}

function openRecharge() {
  const user = Auth.get();
  if (!user?.code) { window.location.href = 'login.html'; return; }

  let el = document.getElementById('sts-recharge-modal');
  if (!el) {
    el = document.createElement('div');
    el.id = 'sts-recharge-modal';
    el.style.cssText = 'display:none;position:fixed;inset:0;background:rgba(0,0,0,.35);'
      + 'z-index:999;align-items:center;justify-content:center;';
    el.innerHTML = `
      <div style="background:var(--paper);border-radius:14px;padding:28px;max-width:400px;width:90%;box-shadow:var(--shadow-md);">
        <h3 style="margin-bottom:6px;">Top up your wallet</h3>
        <p style="font-size:13px;color:var(--ink-2);margin-bottom:18px;">
          Pay any amount on our secure Razorpay page (1 rupee = 1 credit). Your balance usually updates within minutes, but it can take a few hours.
        </p>
        <label class="text-xs text-muted" for="sts-recharge-amount" style="display:none">Amount</label>
        <input id="sts-recharge-amount" type="hidden" min="1" max="100000" step="1" inputmode="numeric" placeholder="2000"
          style="width:100%;padding:10px 12px;border:1px solid var(--border);border-radius:8px;margin:6px 0 20px;font-size:15px;">
        <div style="display:flex;gap:10px;">
          <button class="btn btn--primary" id="sts-recharge-go">Continue to payment</button>
          <button class="btn btn--outline" id="sts-recharge-cancel">Cancel</button>
        </div>
      </div>`;
    el.addEventListener('click', (e) => { if (e.target === el) closeRecharge(); });
    document.body.appendChild(el);

    const input = el.querySelector('#sts-recharge-amount');
    el.querySelector('#sts-recharge-go').onclick = () => rechargeViaRazorpay(Number(input.value));
    el.querySelector('#sts-recharge-cancel').onclick = closeRecharge;
    input.addEventListener('keydown', (e) => {
      if (e.key === 'Enter') rechargeViaRazorpay(Number(input.value));
    });
  }

  el.querySelector('#sts-recharge-amount').value = '';
  el.style.display = 'flex';
  setTimeout(() => el.querySelector('#sts-recharge-amount').focus(), 50);
}

function closeRecharge() {
  const el = document.getElementById('sts-recharge-modal');
  if (el) el.style.display = 'none';
}

document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeRecharge(); });

async function rechargeViaRazorpay() {
  const user = Auth.get();
  if (!user?.code) { toast('Sign in first.', 'error'); return; }
  const page = window.STS_PAYMENT_PAGE_URL;
  if (!page) { toast('Payments are not set up yet — please tell your tutor.', 'error'); return; }
  closeRecharge();
  try { await navigator.clipboard.writeText(user.code); } catch {}
  await uiConfirm({ title: 'Add credits',
    body: `On the payment page, enter your student code exactly as shown:

${user.code}

(1 rupee = 1 credit. It's copied to your clipboard.) Credits usually appear within minutes, but can take a few hours. Keep your Razorpay payment ID until they do.`,
    okLabel: 'Open payment page' }) && window.open(page, '_blank', 'noopener');
}

function toast(msg, type = '', duration = 3500) {
  let stack = document.querySelector('.toast-stack');
  if (!stack) { stack = document.createElement('div'); stack.className = 'toast-stack'; document.body.appendChild(stack); }
  const el = document.createElement('div');
  el.className = `toast${type ? ` toast--${type}` : ''}`;
  el.textContent = msg;
  stack.appendChild(el);
  setTimeout(() => el.remove(), duration);
}

function buildNav(activePage = '') {
  const user = Auth.get();
  const isTutor = user?.role === 'tutor';
  const links = [
    { href:'lectures.html',  label:'Lectures' },
    { href:'practice.html',  label:'Practice' },
    { href:'flashcards.html', label:'Flashcards' },
    { href:'games.html',     label:'Games' },
    { href:'classes.html',   label:'Classes' },
    { href:'blog.html',      label:'Notes' },
    { href:'pricing.html',   label:'Pricing' },
  ];
  return `<nav class="nav"><div class="nav__inner">
    <a href="index.html" class="nav__logo">SitThruSAT</a>
    <div class="nav__links">${links.map(l => `<a href="${l.href}" class="nav__link${activePage===l.href?' active':''}">${l.label}</a>`).join('')}
      <a href="${isTutor?'help-tutor.html':'help-student.html'}" class="nav__link nav__phone">Help</a>
      ${user ? '<a href="#" class="nav__link nav__phone" onclick="signOut();return false;">Sign out</a>' : ''}</div>
    <div class="search-trigger" onclick="openSearch()"><i class="ti ti-search"></i> <span>Search</span> <span class="search-trigger__kbd">/</span></div>
    <div class="nav__actions">
      <button id="nav-install-btn" class="btn btn--ghost btn--sm btn--icon hidden" title="Install app" onclick="promptInstall()"><i class="ti ti-download"></i></button>
      <a href="${isTutor?'help-tutor.html':'help-student.html'}" class="btn btn--ghost btn--sm btn--icon nav__desk" title="Help"><i class="ti ti-help-circle"></i></a>
      ${user
        ? `<a href="${isTutor?'tutor.html':'dashboard.html'}" class="btn btn--ghost btn--sm nav__me">${isTutor?'Tutor dash':firstName(user)||'Dashboard'}</a>
           ${!isTutor ? `<a href="account.html" class="btn btn--ghost btn--sm btn--icon" title="Account"><i class="ti ti-user-circle"></i></a>` : ''}
           <button onclick="signOut()" class="btn btn--ghost btn--sm nav__desk">Sign out</button>`
        : `<a href="login.html" class="btn btn--outline btn--sm">Sign in</a>
           <a href="login.html?action=signup" class="btn btn--primary btn--sm">Join free</a>`}
      <button class="nav__toggle" onclick="toggleMobileNav()" aria-label="Menu" title="Menu"><i class="ti ti-menu-2"></i></button>
    </div>
  </div></nav>`;
}
function toggleMobileNav() {
  document.querySelector('.nav')?.classList.toggle('nav--open');
}
function mountSkipLink() {
  if (document.querySelector('.skip-link')) return;
  const target = document.querySelector('main') || document.getElementById('app');
  if (!target) return;
  if (!target.id) target.id = 'main-content';
  target.setAttribute('tabindex', '-1');

  const a = document.createElement('a');
  a.className = 'skip-link';
  a.href = '#' + target.id;
  a.textContent = 'Skip to content';
  a.addEventListener('click', () => setTimeout(() => target.focus(), 0));
  document.body.insertBefore(a, document.body.firstChild);
}

function initNav(activePage) {
  const el = document.getElementById('nav-mount');
  if (el) el.innerHTML = buildNav(activePage);
  mountSkipLink();
  document.querySelectorAll('.nav__links .nav__link').forEach(a => {
    a.addEventListener('click', () => document.querySelector('.nav')?.classList.remove('nav--open'));
  });
  document.addEventListener('click', (e) => {
    const nav = document.querySelector('.nav');
    if (nav?.classList.contains('nav--open') && !nav.contains(e.target)) nav.classList.remove('nav--open');
  });
  window.addEventListener('resize', () => {
    if (window.innerWidth > 768) document.querySelector('.nav')?.classList.remove('nav--open');
  });
  initSearch();
  initSupportWidget();
}
function signOut() { try { window.NeonShim?.signOut(); } catch {} Auth.clear(); localStorage.removeItem('sts_progress'); _persistClear(); window.location.href = 'index.html'; }

let _supportPollTimer = null;
let _supportOpen = false;

function initSupportWidget() {
  const user = Auth.get();
  if (!user?.code || user.role === 'tutor' || document.getElementById('support-widget')) return;

  const el = document.createElement('div');
  el.id = 'support-widget';
  el.innerHTML = `
    <button class="support-fab" onclick="toggleSupportChat()" aria-label="Contact support"><i class="ti ti-message-circle-2"></i></button>
    <div class="support-panel" id="support-panel">
      <div class="support-panel__head">
        <span>Message your tutor</span>
        <button class="support-panel__close" onclick="toggleSupportChat()" aria-label="Close"><i class="ti ti-x"></i></button>
      </div>
      <div class="support-panel__messages" id="support-messages"><p class="text-sm text-muted" style="padding:12px;">Loading…</p></div>
      <div class="support-panel__input">
        <input type="text" id="support-input" placeholder="Type a message…" onkeydown="if(event.key==='Enter')sendSupportMessage()">
        <button class="btn btn--primary btn--sm" onclick="sendSupportMessage()">Send</button>
      </div>
    </div>`;
  document.body.appendChild(el);
}

function toggleSupportChat() {
  _supportOpen = !_supportOpen;
  document.getElementById('support-panel')?.classList.toggle('open', _supportOpen);
  clearInterval(_supportPollTimer);
  _supportPollTimer = null;
  if (_supportOpen) {
    loadSupportMessages({ fresh: true });
    _supportPollTimer = setInterval(() => loadSupportMessages({ fresh: true }), 8000);
  }
}

async function loadSupportMessages(opts = {}) {
  const user = Auth.get();
  if (!user?.code) return;
  const all = await loadTSV('data/support_messages.tsv',
    { filter: { student_code: user.code }, fresh: !!opts.fresh });
  if (loadFailed(all)) return;
  const mine = all.filter(m => m.student_code === user.code).sort((a, b) => (a.timestamp || '').localeCompare(b.timestamp || ''));
  const el = document.getElementById('support-messages');
  if (!el) return;
  el.innerHTML = mine.length
    ? mine.map(m => `<div class="support-msg support-msg--${m.sender}"><span>${m.message}</span></div>`).join('')
    : '<p class="text-sm text-muted" style="padding:12px;">No messages yet — say hi to your tutor.</p>';
  el.scrollTop = el.scrollHeight;
}

async function sendSupportMessage() {
  const user = Auth.get();
  const input = document.getElementById('support-input');
  const message = input.value.trim();
  if (!message) return;
  input.value = '';
  const res = await sheetsPost('support_send', null, { student_code: user.code, sender: 'student', message });
  if (!res || !res.ok) { toast('Message failed to send — check your connection.', 'error'); return; }
  loadSupportMessages({ fresh: true });
}

let _searchIndex = null;
let _searchLoading = null;

function initSearch() {
  if (document.getElementById('search-overlay')) return;
  const overlay = document.createElement('div');
  overlay.className = 'search-overlay';
  overlay.id = 'search-overlay';
  overlay.innerHTML = `
    <div class="search-panel" onclick="event.stopPropagation()">
      <div class="search-panel__input-row">
        <i class="ti ti-search"></i>
        <input class="search-panel__input" id="search-input" placeholder="Search lectures, notes, flashcards…" autocomplete="off">
        <span class="search-panel__close" onclick="closeSearch()">esc</span>
      </div>
      <div class="search-panel__results" id="search-results"></div>
    </div>`;
  overlay.addEventListener('click', closeSearch);
  document.body.appendChild(overlay);

  document.getElementById('search-input').addEventListener('input', e => runSearch(e.target.value));

  document.addEventListener('keydown', e => {
    const overlayOpen = document.getElementById('search-overlay')?.classList.contains('open');
    if (!overlayOpen && e.key === '/' && !['INPUT','TEXTAREA','SELECT'].includes(document.activeElement?.tagName)) {
      e.preventDefault(); openSearch();
    } else if (!overlayOpen && (e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
      e.preventDefault(); openSearch();
    } else if (overlayOpen && e.key === 'Escape') {
      closeSearch();
    }
  });
}

async function ensureSearchIndex() {
  if (_searchIndex) return _searchIndex;
  if (_searchLoading) return _searchLoading;
  _searchLoading = Promise.all([
    loadTSV('data/lectures.tsv'),
    loadTSV('data/notes.tsv'),
    loadTSV('data/flashcards.tsv'),
  ]).then(([lectures, notes, flashcards]) => {
    _searchIndex = { lectures, notes, flashcards };
    return _searchIndex;
  });
  return _searchLoading;
}

let _katexLoading = null;
function ensureKatex() {
  if (window.renderMathInElement) return Promise.resolve();
  if (_katexLoading) return _katexLoading;
  const CDN = 'https://cdn.jsdelivr.net/npm/katex@0.16.11/dist';
  const add = (tag, attrs) => new Promise(res => {
    const el = Object.assign(document.createElement(tag), attrs);
    el.onload = res;
    el.onerror = res;
    document.head.appendChild(el);
  });
  _katexLoading = (async () => {
    if (!document.querySelector('link[href*="katex"]')) {
      await add('link', { rel: 'stylesheet', href: `${CDN}/katex.min.css` });
    }
    if (!window.katex) await add('script', { src: `${CDN}/katex.min.js` });
    await add('script', { src: `${CDN}/contrib/auto-render.min.js` });
  })();
  return _katexLoading;
}

function openSearch() {
  const overlay = document.getElementById('search-overlay');
  if (!overlay) return;
  overlay.classList.add('open');
  const input = document.getElementById('search-input');
  input.value = '';
  document.getElementById('search-results').innerHTML = '';
  setTimeout(() => input.focus(), 10);
  ensureSearchIndex();
  ensureKatex();
}
function closeSearch() {
  document.getElementById('search-overlay')?.classList.remove('open');
}

let _searchDebounce = null;
function runSearch(query) {
  clearTimeout(_searchDebounce);
  _searchDebounce = setTimeout(() => doSearch(query.trim()), 120);
}

async function doSearch(query) {
  const resultsEl = document.getElementById('search-results');
  if (!query) { resultsEl.innerHTML = ''; return; }
  const index = await ensureSearchIndex();
  const q = query.toLowerCase();
  const match = (fields) => fields.some(f => (f || '').toLowerCase().includes(q));

  const lectures = index.lectures.filter(l => match([l.title, l.summary, l.skill, l.domain])).slice(0, 6);
  const notes = index.notes.filter(n => match([n.title, n.summary, n.tags])).slice(0, 6);
  const flashcards = index.flashcards.filter(f => match([f.front, f.back, f.domain])).slice(0, 6);

  if (!lectures.length && !notes.length && !flashcards.length) {
    resultsEl.innerHTML = `<div class="search-panel__empty">No results for "${query}"</div>`;
    return;
  }

  const group = (label, items, render) => items.length
    ? `<div class="search-group__label">${label}</div>${items.map(render).join('')}` : '';

  resultsEl.innerHTML =
    group('Lectures', lectures, l => `
      <div class="search-result" onclick="location.href='lectures.html?domain=${l.domain}&highlight=${l.id}'">
        <div class="search-result__title">${l.title}</div>
        <div class="search-result__snippet">${l.summary || ''}</div>
      </div>`) +
    group('Notes', notes, n => `
      <div class="search-result" onclick="location.href='post.html?id=${n.id}'">
        <div class="search-result__title">${n.title}</div>
        <div class="search-result__snippet">${n.summary || ''}</div>
      </div>`) +
    group('Flashcards', flashcards, f => `
      <div class="search-result" onclick="location.href='flashcards.html?domain=${f.domain}'">
        <div class="search-result__title">${f.front}</div>
        <div class="search-result__snippet">${f.back || ''}</div>
      </div>`);

  await ensureKatex();
  renderMath(resultsEl);
}

function renderMath(el) {
  if (!window.renderMathInElement || !el) return;
  try {
    window.renderMathInElement(el, {
      delimiters: [
        { left: '\\(', right: '\\)', display: false },
        { left: '\\[', right: '\\]', display: true },
      ],
      throwOnError: false,
    });
  } catch (e) { }
}

const CHOICE_KEYS = ['A','B','C','D','E','F','G','H'];

function isGridQuestion(q) {
  return q && q.type === 'grid';
}

function parseChoices(q) {
  const raw = (q && q.choices ? String(q.choices) : '').split('|');
  const nonBlank = raw.filter(c => (c || '').trim());
  const prefixed = nonBlank.filter(c => /^\s*[A-H]\)/.test(c));
  const usePrefix = nonBlank.length > 0 && prefixed.length === nonBlank.length;

  const out = [];
  raw.forEach((c, i) => {
    const t = (c || '').trim();
    if (!t) return;
    const m = t.match(/^([A-H])\)\s*/);
    if (usePrefix && m) out.push({ key: m[1], text: t.slice(m[0].length) });
    else if (CHOICE_KEYS[i]) out.push({ key: CHOICE_KEYS[i], text: t.replace(/^[A-H]\)\s*/, '') });
  });
  return out;
}

function evalNumeric(s) {
  const t = String(s == null ? '' : s).trim().replace(/\s+/g, '');
  if (!t) return NaN;
  const frac = t.match(/^(-?\d*\.?\d+)\/(-?\d*\.?\d+)$/);
  if (frac) {
    const den = parseFloat(frac[2]);
    return den === 0 ? NaN : parseFloat(frac[1]) / den;
  }
  return parseFloat(t.replace(/^\+/, ''));
}

function checkAnswer(q, value) {
  if (!q) return false;
  if (isGridQuestion(q)) {
    const expected = String(q.answer_value || q.answer || '').trim();
    const given = String(value == null ? '' : value).trim();
    if (!given) return false;
    if (given.toLowerCase() === expected.toLowerCase()) return true;
    const a = evalNumeric(given), b = evalNumeric(expected);
    return !isNaN(a) && !isNaN(b) && Math.abs(a - b) < 0.01;
  }
  return String(value || '').trim().toUpperCase() === String(q.answer || '').trim().toUpperCase();
}

function stimulusHTML(q) {
  if (!q) return '';
  const parts = [];
  if (q.figure) parts.push(`<img class="q-figure" src="${q.figure}" alt="Figure for this question" loading="lazy">`);
  if (q.context) parts.push(`<div class="q-context">${q.context}</div>`);
  return parts.length ? `<div class="q-stimulus">${parts.join('')}</div>` : '';
}

Object.assign(window, {
  Auth, API, parseTSV, loadTSV, loadQbankTSVs, allQuestions,
  selectQuestions, seededShuffle, buildAdaptiveSet, buildMockModule1, buildMockModule2, recordResponse, getProgressCache, syncProgress,
  pendingEnqueue, _tryFlush, toast, initNav, signOut,
  getWalletBalance, buyItem, askScholarship, scholarshipTypes, refreshMe, loadLessons, blanoLectures, practiceLink, skillLabel, firstName, escText, STS_SKILL_LABELS, rechargeViaRazorpay, openRecharge, closeRecharge,
  renderMath, displayDate, uiPrompt, uiConfirm,
  parseChoices, checkAnswer, isGridQuestion, evalNumeric, stimulusHTML,
});

const SHEETS_URL = window.STS_SHEETS_URL
  || localStorage.getItem('sts_webapp_url')
  || '';

(function installNeonFetch() {
  if (!SHEETS_URL || window.__stsFetchPatched || !window.NeonShim) return;
  window.__stsFetchPatched = true;
  const base = SHEETS_URL.replace(/\/+$/, '');
  const realFetch = window.fetch.bind(window);
  window.fetch = async function (input, init) {
    const url = typeof input === 'string' ? input : (input && input.url) || '';
    if (!url.replace(/\/+$/, '').startsWith(base)) return realFetch(input, init);
    const json = await window.NeonShim.handle(url, init);
    return new Response(JSON.stringify(json), { status: 200, headers: { 'Content-Type': 'application/json' } });
  };
})();

const SHEET_KEY_MAP = {
  'data/students.tsv':           'students',
  'data/classes.tsv':            'classes',
  'data/wallet_ledger.tsv':      'wallet',
  'data/attendance.tsv':         'attendance',
  'data/scholarships.tsv':       'scholarships',
  'data/grades.tsv':             'grades',
  'data/cohort_quizzes.tsv':     'cohort_quizzes',
  'data/cohort_results.tsv':     'cohort_results',
  'data/together_sessions.tsv':  'together_sessions',
  'data/duels.tsv':              'duels',
  'data/availability.tsv':       'availability',
  'data/progress_snapshots.tsv': 'progress_snapshots',
  'data/responses.tsv':          'responses',
  'data/bookings.tsv':           'bookings',
  'data/together_answers.tsv':   'together_answers',
  'data/whiteboards.tsv':        'whiteboards',
  'data/support_messages.tsv': 'support_messages',
};

const PERSIST_TTL = {
  questions:           1800,
  lectures:             600,
  notes:                600,
  students:             300,
  scholarships:         300,
  classes:               60,
  availability:          60,
  cohort_quizzes:        60,
};
const PERSIST_PREFIX = 'sts_c_';
const PERSIST_MAX_BYTES = 512 * 1024;

function _persistRead(cacheKey, ttl) {
  try {
    const raw = sessionStorage.getItem(PERSIST_PREFIX + cacheKey);
    if (!raw) return null;
    const { t, rows } = JSON.parse(raw);
    if (Date.now() - t > ttl * 1000) {
      sessionStorage.removeItem(PERSIST_PREFIX + cacheKey);
      return null;
    }
    return rows;
  } catch { return null; }
}

function _persistWrite(cacheKey, rows) {
  try {
    const payload = JSON.stringify({ t: Date.now(), rows });
    if (payload.length > PERSIST_MAX_BYTES) return;
    sessionStorage.setItem(PERSIST_PREFIX + cacheKey, payload);
  } catch { }
}

function _persistClear(cacheKey) {
  try {
    if (cacheKey) { sessionStorage.removeItem(PERSIST_PREFIX + cacheKey); return; }
    Object.keys(sessionStorage)
      .filter(k => k.startsWith(PERSIST_PREFIX))
      .forEach(k => sessionStorage.removeItem(k));
  } catch { }
}

const _origLoadTSV = loadTSV;
window.loadTSV = async function(path, opts) {
  const sheetKey = SHEET_KEY_MAP[path];
  if (sheetKey && SHEETS_URL) {
    const qs = opts && opts.filter
      ? Object.entries(opts.filter).filter(([, v]) => v != null && v !== '')
          .map(([k, v]) => `&${encodeURIComponent(k)}=${encodeURIComponent(v)}`).join('')
      : '';
    const cacheKey = '__sheets_' + sheetKey + qs;
    const ttl = PERSIST_TTL[sheetKey];

    const fresh = !!(opts && opts.fresh);
    if (!fresh) {
      if (_tsvCache[cacheKey]) return _tsvCache[cacheKey];
      if (_tsvInflight[cacheKey]) return _tsvInflight[cacheKey];
      if (ttl) {
        const stored = _persistRead(cacheKey, ttl);
        if (stored) { _tsvCache[cacheKey] = stored; return stored; }
      }
    } else if (_tsvInflight[cacheKey]) {
      return _tsvInflight[cacheKey];
    }

    const keyQs = '';

    _tsvInflight[cacheKey] = (async () => {
      try {
        const r = await fetch(`${SHEETS_URL}?sheet=${sheetKey}${qs}${keyQs}`);
        const json = await r.json();
        if (json.ok && json.rows) {
          _tsvCache[cacheKey] = json.rows;
          if (ttl) _persistWrite(cacheKey, json.rows);
          return json.rows;
        }
        console.warn('Sheets fetch failed for', sheetKey, '—', json.error || 'malformed response');
      } catch (e) {
        console.warn('Sheets fetch failed for', sheetKey, '—', e.message);
      } finally {
        delete _tsvInflight[cacheKey];
      }
      return markFailed([]);
    })();
    return _tsvInflight[cacheKey];
  }
  return _origLoadTSV(path);
};

function tutorKey() {
  try { return (Auth.isTutor() && localStorage.getItem('sts_token')) ? 'session' : ''; } catch { return ''; }
}

function requireTutorKey(what) {
  if (tutorKey()) return true;
  if (document.getElementById('sts-tutor-key-bar')) return false;

  const bar = document.createElement('div');
  bar.id = 'sts-tutor-key-bar';
  bar.style.cssText = 'background:#111;color:#fff;padding:10px 14px;display:flex;'
    + 'gap:10px;align-items:center;font-size:13px;flex-wrap:wrap;';
  bar.innerHTML = `<span>Sign in as the tutor to use ${what || 'this page'}.</span>
    <a href="tutor-login.html" style="padding:6px 12px;border-radius:6px;background:#fff;color:#111;font-size:13px;text-decoration:none;">Tutor sign-in</a>`;
  document.body.insertBefore(bar, document.body.firstChild);
  return false;
}
window.requireTutorKey = requireTutorKey;
function setTutorKey() { }
window.tutorKey = tutorKey;
window.setTutorKey = setTutorKey;

async function sheetsPost(action, sheet, data, extra) {
  const payload = { action, sheet, data, ...extra };
  if (!SHEETS_URL) { pendingEnqueue(payload); return null; }
  try {
    const r = await fetch(SHEETS_URL, {
      method: 'POST',
      body: JSON.stringify(payload),
    });
    return r.json();
  } catch (e) {
    pendingEnqueue(payload);
    return null;
  }
}

window.sheetsPost = sheetsPost;

// Members-only lectures live in an encrypted list; owners see them merged into the public list.
const _loadTSVBase = window.loadTSV;
window.loadTSV = async function (path, opts) {
  const rows = await _loadTSVBase(path, opts);
  if (path === 'data/lectures.tsv' && window.NeonShim && !Auth.isGuest()) {
    const extra = await window.NeonShim.loadPacks(parseTSV, 'lectures-');
    const all = [...rows, ...extra.map(r => ({ ...r, min_tier: 'paid' }))];
    const cms = await window.NeonShim.cmsRows('lecture');
    return cms.length ? window.NeonShim.applyCms(all, cms) : (extra.length ? all : rows);
  }
  return rows;
};
