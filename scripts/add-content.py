"""Append one question or lecture row from workflow inputs (env vars, never shell-interpolated).
   python scripts/add-content.py question|lecture
Question access: free -> data/qbank/questions.tsv (public), paid -> data/qbank/packs/<domain>.tsv (encrypted).
Lecture  access: free -> data/lectures.tsv (public list), members -> data/lectures-members.tsv (encrypted).
The workflow runs check-content.py afterwards and opens a PR, so a bad row cannot reach main."""
import datetime, os, pathlib, re, sys, time

ROOT = pathlib.Path(__file__).resolve().parent.parent
env = lambda k: re.sub(r'[\t\r\n]+', ' ', os.environ.get(k, '')).strip()
now = datetime.datetime.now(datetime.timezone.utc)
uid = 'N' + now.strftime('%y%m%d') + '-' + format(int(time.time() * 1000) % 36 ** 4, 'x').upper()


def append(path, header_cols, values):
    text = path.read_text(encoding='utf-8')
    if text.split('\n', 1)[0].split('\t') != header_cols:
        sys.exit('%s: unexpected header' % path.name)
    if not text.endswith('\n'):
        text += '\n'
    path.write_text(text + '\t'.join(values) + '\n', encoding='utf-8', newline='')
    print('added', values[0], 'to', path.relative_to(ROOT))


DOMAINS = ('algebra', 'advanced_math', 'geometry', 'psda')
if len(sys.argv) < 2 or sys.argv[1] not in ('question', 'lecture'):
    sys.exit(__doc__)

if sys.argv[1] == 'question':
    cols = ['id', 'domain', 'skill', 'difficulty', 'type', 'question', 'choices', 'answer',
            'answer_value', 'explanation', 'mock_eligible', 'context', 'figure']
    domain, typ = env('DOMAIN'), env('TYPE')
    if domain not in DOMAINS:
        sys.exit('domain must be one of %s' % (DOMAINS,))
    # mcq: choices as "A) .. | B) .. | C) .. | D) ..";  grid: the numeric answer goes in ANSWER
    row = dict(id=uid, domain=domain, skill=env('SKILL'), difficulty=env('DIFFICULTY'), type=typ,
               question=env('QUESTION'), choices=env('CHOICES') if typ == 'mcq' else '',
               answer=env('ANSWER') if typ == 'mcq' else '', answer_value='' if typ == 'mcq' else env('ANSWER'),
               explanation=env('EXPLANATION'), mock_eligible='1', context='', figure='')
    dest = ROOT / 'data/qbank/questions.tsv' if env('ACCESS') == 'free' else ROOT / 'data/qbank/packs' / (domain + '.tsv')
    append(dest, cols, [row[c] for c in cols])
else:
    cols = ['id', 'title', 'domain', 'skill', 'format', 'yt_id', 'min_tier', 'duration_min',
            'published_date', 'summary', 'class_id', 'unit', 'syllabus_order']
    m = re.search(r'(?:v=|youtu\.be/|embed/|live/)([\w-]{11})', env('YOUTUBE')) or re.fullmatch(r'([\w-]{11})', env('YOUTUBE'))
    if not m:
        sys.exit('could not read a YouTube id from the link')
    members = env('ACCESS') == 'members'
    row = dict(id=uid, title=env('TITLE'), domain=env('DOMAIN'), skill=env('SKILL'), format='video', yt_id=m.group(1),
               min_tier='paid' if members else 'student', duration_min='', published_date=now.strftime('%Y-%m-%d'),
               summary=env('SUMMARY'), class_id='', unit='', syllabus_order='')
    append(ROOT / 'data' / ('lectures-members.tsv' if members else 'lectures.tsv'), cols, [row[c] for c in cols])
