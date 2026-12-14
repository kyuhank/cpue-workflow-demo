"""Check that the saved-run replay follows the recorded event order with no network.

Usage: python scripts/check-replay.py [PAGE]   (default: docs/index.html)

The page is opened from a file with the browser offline. The replay must feed
the saved events in their recorded order, show the QC return loop, finish in
about one minute of page time, label itself as a replay with the recorded date
and run, and leave every job showing its saved record.
"""
import json
from pathlib import Path
import re
import sys

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
PAGE = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / 'docs/index.html'
LOOP = [('qc', 'failed'), ('submission', 'returned'), ('submission', 'running'),
        ('submission', 'complete'), ('qc', 'running'), ('qc', 'complete'),
        ('database', 'running'), ('database', 'complete')]


def subsequence(needle, haystack):
    position = 0
    for item in haystack:
        if position < len(needle) and item == needle[position]:
            position += 1
    return position == len(needle)


def payload_of(path):
    html = path.read_text()
    match = re.search(r'<script id="demo-payload" type="application/json">(.*?)</script>', html, re.S)
    if not match:
        raise SystemExit(f'No saved payload in {path}')
    return json.loads(match.group(1))


payload = payload_of(PAGE)
keys = {job['key'] for job in payload['jobs']}
expected = [[event['job'], event['state'], event.get('activity') or '']
            for event in payload['saved'].get('events', []) if event.get('job') in keys]
pairs = [(job, state) for job, state, _ in expected]
assert expected, 'The saved example has no recorded events'
assert subsequence(LOOP, pairs), 'Saved events do not contain the QC return loop in order'
first_fail = pairs.index(('qc', 'failed'))
assert pairs.index(('database', 'running')) > first_fail, 'The database loaded before QC failed'

with sync_playwright() as playwright:
    browser = playwright.chromium.launch()
    context = browser.new_context(offline=True, viewport={'width': 1280, 'height': 800})
    remote = []
    context.on('request', lambda request: remote.append(request.url)
               if not request.url.startswith(('file:', 'data:', 'blob:', 'about:')) else None)
    page = context.new_page()
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)))
    page.clock.install()
    page.goto(PAGE.as_uri())
    page.clock.run_for(8000)
    page.wait_for_selector('#replay-bar:not([hidden])', timeout=10000)
    assert page.locator('#mode').input_value() == 'saved', 'Offline page did not fall back to the saved example'
    label = page.locator('#replay-label').inner_text()
    assert re.search(r'recorded \d{4}-\d{2}-\d{2}', label), f'Replay label has no recorded date: {label}'
    assert re.search(r'\brun\b', label, re.I), f'Replay label has no run identity: {label}'
    assert 'live' not in label.lower(), f'Replay label must not call itself live: {label}'

    page.evaluate("""() => {
        window.__replayed = [];
        const original = window.handleEvent;
        window.handleEvent = (event) => {
            if (event.job) window.__replayed.push([event.job, event.state, event.activity || '']);
            return original(event);
        };
    }""")
    page.locator('#replay-run').click()
    page.clock.run_for(20000)
    title = page.locator('#status-title').inner_text()
    message = page.locator('#status-message').inner_text()
    assert page.locator('#replay-stop').is_visible(), 'Replay stopped early'
    assert title.startswith('Replay') or 'Replay' in message, f'Status does not say replay: {title} / {message}'
    page.clock.run_for(45000)
    page.wait_for_function("document.querySelector('#status-title').textContent.includes('Replay finished')",
                           timeout=10000)

    replayed = page.evaluate('window.__replayed')
    assert replayed == expected, 'Replay order differs from the saved event log'
    same = page.evaluate("""() => Object.keys(payload.saved.records).every((key) =>
        JSON.stringify(records[key]) === JSON.stringify(payload.saved.records[key]))""")
    assert same, 'A job does not show its saved record after the replay'
    checksums = page.evaluate("""() => Object.values(payload.saved.records).every((record) =>
        Object.values(record.outputs || {}).every((value) => /^[0-9a-f]{64}$/.test(value)))""")
    assert checksums, 'A saved result has no recorded SHA-256 checksum'
    # Each saved job execution has its own label, numbered in start order within its round.
    labels = page.evaluate("() => Object.values(payload.saved.records).map((record) => record.run_id)")
    assert len(set(labels)) == len(labels), f'Saved job labels repeat: {labels}'
    assert all(re.fullmatch(r'Run \d{2} \(round \d+\)', label) for label in labels), labels
    shown = page.evaluate("() => [...document.querySelectorAll('.workflow-node .node-run')].map((text) => text.dataset.run)")
    assert sorted(shown) == sorted(labels), 'Diagram nodes do not show the saved job labels'
    assert not errors, f'Page errors: {errors}'
    assert all('functions/v1' in url or url.endswith('live-status.json') for url in remote), \
        f'Unexpected network requests: {sorted(set(remote))}'
    browser.close()

print(f'Replay check passed: {len(expected)} saved events in recorded order, QC return loop shown, offline.')
