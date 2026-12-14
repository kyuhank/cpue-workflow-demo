#!/usr/bin/env python3
"""Capture Saved-view tasks, MSE jobs and the mse_summary record from the
locally served 1.15.1 docs/ site, with the settings of scripts/capture-publication.py
(1280 x 720 CSS px, device scale 3.4), plus per-field task details."""
import hashlib, json, sys
from pathlib import Path
from playwright.sync_api import sync_playwright
import os
CHROME = os.environ.get("CHROME")  # path to a Chromium binary; None uses Playwright's own

url, source, destination = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
destination.mkdir(parents=True, exist_ok=False)
scale = 3.4
BOUNDS = """const bounds = el => { const r = el.getBoundingClientRect();
  return {x:r.x+scrollX,y:r.y+scrollY,width:r.width,height:r.height}; };"""
requests = []
with sync_playwright() as playwright:
    browser = playwright.chromium.launch(headless=True, executable_path=CHROME)
    page = browser.new_page(viewport={'width': 1280, 'height': 720}, device_scale_factor=scale)
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)))
    page.on('request', lambda r: requests.append(r.url))
    blocked = []
    def guard(route):
        blocked.append(route.request.url); route.abort()
    page.route(lambda u: u.startswith('http') and not u.startswith('http://127.0.0.1:'), guard)
    page.goto(url + '#orchestration')
    if page.evaluate("document.querySelector('#mode').value") != 'saved':
        page.select_option('#mode', 'saved')  # 'View example', as a reader selects it
    page.wait_for_function("document.querySelector('#mode').value === 'saved'")
    page.locator('#tasks .mse').wait_for(state='visible')
    tasks = page.evaluate("() => {" + BOUNDS + """
      return {tasks:[...document.querySelectorAll('#tasks .task')].map(el => ({
        class:el.className,name:el.querySelector('.task-name').innerText,
        bounds:bounds(el),heading:bounds(el.querySelector('.task-name')),
        responsibility:bounds(el.querySelector('.task-responsibility'))}))};
    }""")
    details = page.evaluate("""() => {
      const box = r => ({x:r.x+scrollX,y:r.y+scrollY,width:r.width,height:r.height,
        top:r.top+scrollY,right:r.right+scrollX,bottom:r.bottom+scrollY,left:r.left+scrollX});
      const text = el => { const range = document.createRange(); range.selectNodeContents(el);
        return box(range.getBoundingClientRect()); };
      const names = ['task-card-heading','task-name','task-responsibility','task-progress'];
      return {coordinate_system:'document CSS pixels', tasks:[...document.querySelectorAll('#tasks .task')].map(el => {
        const fields = {};
        for (const n of names) { const c = el.querySelector('.' + n); if (!c) continue;
          fields[n] = {bounds:box(c.getBoundingClientRect()), textBounds:text(c),
            font:getComputedStyle(c).fontSize, text:c.innerText}; }
        return {name:el.querySelector('.task-name').innerText, fields};
      })};
    }""")
    page.screenshot(path=str(destination / 'tasks.png'), full_page=True)
    page.locator('#tasks .mse').click()
    page.locator('tr[data-job="mse_summary"]').wait_for(state='visible')
    jobs = page.evaluate("() => {" + BOUNDS + """
      return {rows:[...document.querySelectorAll('.job-table thead tr, #job-table-body tr')].map(el => ({
          job:el.dataset.job || null,bounds:bounds(el),cells:[...el.children].map(c =>
          ({text:c.innerText,bounds:bounds(c)}))}))};
    }""")
    page.screenshot(path=str(destination / 'jobs.png'), full_page=True)
    page.locator('tr[data-job="mse_summary"] .open-job-record').click()
    page.locator('#output-record:visible').wait_for()
    record = page.evaluate("""() => {
      const bounds = el => { const r = el.getBoundingClientRect();
        return {x:r.x,y:r.y,width:r.width,height:r.height}; };
      return {coordinate_system:'viewport screenshot; fixed modal; no scroll offset',
        selected_record:'mse_summary',cards:[...document.querySelectorAll('#output-record .record-card')]
          .map(el => ({text:el.innerText,bounds:bounds(el)}))};
    }""")
    page.screenshot(path=str(destination / 'record.png'))
    full_record = page.evaluate('currentOutput.record')
    assert not errors, errors
    width = page.evaluate('document.documentElement.clientWidth')
    sha = hashlib.sha256(source.read_bytes()).hexdigest()
    for name, metadata in [('tasks', tasks), ('task-details', details), ('jobs', jobs), ('record', record)]:
        metadata.update(device_scale_factor=scale, mode='saved', viewport={'width':1280,'height':720},
                        document_width=width, source_reader_sha256=sha)
        (destination / f'{name}.json').write_text(json.dumps(metadata, indent=2) + '\n')
    browser.close()
foreign = sorted({u for u in requests if not u.startswith(url.rsplit('/', 1)[0]) and not u.startswith('data:') and not u.startswith('blob:')})
(destination.parent / ('capture-requests-' + destination.name + '.json')).write_text(json.dumps(
    {'url': url, 'requests': len(requests), 'blocked_external_requests': blocked, 'non_local_requests': foreign,
     'record_run_id': full_record.get('run_id'), 'record_execution': full_record.get('execution'),
     'record_source': full_record.get('source')}, indent=2) + '\n')
print('PASS', len(requests), 'requests;', len(foreign), 'non-local')
