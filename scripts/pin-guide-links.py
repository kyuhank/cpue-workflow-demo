"""Point the job guides' code links at the commits in source-lock.template.json.

Run after changing the pinned commits:

    python3 scripts/pin-guide-links.py

It rewrites links of the form <repository>/blob/<commit>/ in jobs/*/README.md
and the commits in examples/analyst-repositories.yaml. With --check it changes
nothing and exits with status 1 if any file is out of date.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
check = '--check' in sys.argv[1:]
lock = json.loads((ROOT / 'source-lock.template.json').read_text())
pins = {item['repository']: item['commit'] for item in lock['repositories'].values()}

stale = []
for path in sorted(ROOT.glob('jobs/*/README.md')):
    text = path.read_text()
    new = text
    for repository, commit in pins.items():
        new = re.sub(re.escape(repository) + r'/blob/[0-9a-f]{7,40}/',
                     f'{repository}/blob/{commit}/', new)
    if new != text:
        stale.append(path)
        if not check:
            path.write_text(new)

yaml = ROOT / 'examples/analyst-repositories.yaml'
text = yaml.read_text()
new = text
for repository, commit in pins.items():
    new = re.sub(r'(repository: ' + re.escape(repository) + r'\n\s+commit: )[0-9a-f]{40}',
                 lambda match: match.group(1) + commit, new)
if new != text:
    stale.append(yaml)
    if not check:
        yaml.write_text(new)

for path in stale:
    print(('out of date: ' if check else 'updated: ') + str(path.relative_to(ROOT)))
sys.exit(1 if check and stale else 0)
