"""Build data/notes.tsv from data/notes/*.md. Run by CI on every push to main and
safe to run locally:  python scripts/build-content.py

Content lives in git (this is the CMS's source of truth); only operational data
(students, wallet, bookings, progress...) lives in Neon.

A note may start with optional front matter, which Pages CMS writes for you:
    ---
    title: Why students miss nonlinear function questions
    date: 2026-09-05
    category: Advanced Math
    tags: advanced_math,functions
    summary: One-line blurb for the blog card.
    ---
Without front matter the title is the first '# ' / '## ' line, the date comes
from the file's order, and tags/category fall back to DEFAULTS below.
"""
import datetime, pathlib, re

ROOT = pathlib.Path(__file__).resolve().parent.parent
NOTES = ROOT / 'data' / 'notes'
OUT = ROOT / 'data' / 'notes.tsv'
START = datetime.date(2026, 9, 5)
HEAD = ['id', 'title', 'body_url', 'published_date', 'summary', 'tags', 'category']

DEFAULTS = {
    'note001': ('advanced_math,functions,strategy', 'Advanced Math'),
    'note002': ('calculator,desmos,strategy', 'Strategy'),
    'note003': ('strategy,question-types,pacing', 'Strategy'),
    'note004': ('psda,scatterplots,data', 'Data Analysis'),
    'note005': ('algebra,linear,systems', 'Algebra'),
    'note006': ('advanced_math,quadratics', 'Advanced Math'),
    'note007': ('geometry,trigonometry,triangles', 'Geometry'),
    'note008': ('geometry,circles', 'Geometry'),
    'note009': ('psda,statistics,data', 'Data Analysis'),
    'note010': ('advanced_math,exponents,radicals', 'Advanced Math'),
    'note011': ('psda,ratios,percentages,units', 'Data Analysis'),
    'note012': ('advanced_math,expressions,factoring', 'Advanced Math'),
    'note013': ('geometry,area,volume', 'Geometry'),
    'note014': ('psda,probability,tables', 'Data Analysis'),
    'note015': ('strategy,grid-ins,format', 'Strategy'),
    'note016': ('algebra,inequalities,absolute-value', 'Algebra'),
    'note017': ('advanced_math,polynomials,zeros', 'Advanced Math'),
    'note018': ('psda,statistics,inference', 'Data Analysis'),
}


def split_front_matter(text):
    m = re.match(r'^---\s*\n(.*?)\n---\s*\n(.*)$', text, re.S)
    if not m:
        return {}, text
    meta = {}
    for line in m.group(1).splitlines():
        if ':' in line:
            k, v = line.split(':', 1)
            meta[k.strip()] = v.strip().strip('"\'')
    return meta, m.group(2)


def summarise(body):
    lines = [l.strip() for l in body.splitlines()]
    paras = [l for l in lines if l and not l.startswith(('#', '---', ':::', '-', '*', '|'))]
    if not paras:
        return ''
    s = re.sub(r'\*\*(.+?)\*\*', r'\1', paras[0])
    s = re.sub(r'\*(.+?)\*', r'\1', s)
    return s if len(s) <= 180 else s[:177].rsplit(' ', 1)[0] + '...'


def clean(v):
    return re.sub(r'[\t\r\n]+', ' ', str(v)).strip()


def main():
    files = sorted(NOTES.glob('*.md'))
    rows = []
    for i, path in enumerate(files):
        meta, body = split_front_matter(path.read_text(encoding='utf-8'))
        stem = path.stem
        first = next((l for l in body.splitlines() if l.startswith('#')), '')
        tags, cat = DEFAULTS.get(stem, ('strategy', 'Strategy'))
        date = meta.get('date') or (START - datetime.timedelta(days=(len(files) - 1 - i) * 3)).isoformat()
        rows.append([
            stem.upper(),
            meta.get('title') or first.lstrip('#').strip() or stem,
            'data/notes/%s.md' % stem,
            date,
            meta.get('summary') or summarise(body),
            meta.get('tags') or tags,
            meta.get('category') or cat,
        ])
    OUT.write_text('\n'.join(['\t'.join(HEAD)] + ['\t'.join(clean(c) for c in r) for r in rows]) + '\n', encoding='utf-8')
    print('wrote %s (%d notes)' % (OUT.relative_to(ROOT), len(rows)))


if __name__ == '__main__':
    main()
