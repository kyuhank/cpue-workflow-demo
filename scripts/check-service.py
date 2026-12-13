"""Make a real request to the hosted paper API and fail clearly when it is down.

Usage: python3 scripts/check-service.py

Reads the API address from cloud/config.json and requests /info. A paused
Supabase project, a missing configuration or a service that serves another
repository or data version is reported with what to do next. Only the Python
standard library is used, so the scheduled check needs no setup.
"""
import json
from pathlib import Path
import sys
import time
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
CONFIG = json.loads((ROOT / 'cloud/config.json').read_text())
URL = CONFIG['url'].rstrip('/') + '/info'
PAUSED = ('The Supabase project looks paused. Restore it in the Supabase dashboard '
          '(Project settings > General > Restore project), then run this check again.')


def fail(message):
    print(f'::error title=Live service check failed::{message}')
    print(f'FAILED: {message}', file=sys.stderr)
    sys.exit(1)


def request():
    # Edge functions can take several seconds on the first request after a quiet period.
    req = urllib.request.Request(URL, headers={'Accept': 'application/json',
                                               'User-Agent': 'fisheries-workflow-health-check'})
    with urllib.request.urlopen(req, timeout=30) as response:
        return response.status, response.read().decode('utf-8', 'replace')


last = None
for attempt in range(3):
    try:
        status, body = request()
        break
    except urllib.error.HTTPError as error:
        status, body = error.code, error.read().decode('utf-8', 'replace')
        break
    except (urllib.error.URLError, TimeoutError, OSError) as error:
        last = error
        time.sleep(10)
else:
    fail(f'No answer from {URL} after 3 tries ({last}). If the address is right, ' + PAUSED)

if status == 540 or 'paused' in body.lower():
    fail(f'HTTP {status} from {URL}. ' + PAUSED)
if status != 200:
    fail(f'HTTP {status} from {URL}: {body[:300]}')
try:
    info = json.loads(body)
except json.JSONDecodeError:
    fail(f'{URL} did not return JSON: {body[:300]}')
if info.get('configured') is not True:
    fail('The paper API answered but says it is not configured (GitHub App or database settings missing).')
for key in ('repository', 'data_kind', 'source_sha256'):
    if info.get(key) != CONFIG.get(key):
        fail(f'The paper API serves {key}={info.get(key)!r}; this repository expects {CONFIG.get(key)!r}.')

print(f'Live service answered: {URL} (HTTP 200, {info["repository"]}, {info["data_kind"]}).')
