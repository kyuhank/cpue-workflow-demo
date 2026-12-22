"""Summarise the check case without effort creep from its output.json files.

Usage: python3 -I summarise.py RUN BASELINE OUT
  RUN       the run folder of the check case (WORK/run from apply.sh)
  BASELINE  the saved example folder (docs/example)
  OUT       summary JSON to write
"""
import hashlib
import json
import os
import sys

run, baseline, out = sys.argv[1:]


def output(folder, job):
    with open(os.path.join(folder, job, 'output.json'), 'rb') as handle:
        raw = handle.read()
    return raw, json.loads(raw)


jobs = sorted(d for d in os.listdir(baseline) if os.path.exists(os.path.join(baseline, d, 'output.json')))
summary = {'unchanged_outputs': [], 'changed_outputs': [], 'final_B_over_K': {}, 'mse_overall': [], 'mse_cases_B': []}
for job in jobs:
    new_raw, _ = output(run, job)
    old_raw, _ = output(baseline, job)
    summary['unchanged_outputs' if new_raw == old_raw else 'changed_outputs'].append(job)
for job in ('assessment_a1', 'assessment_a2', 'assessment_b1', 'assessment_b2'):
    _, value = output(run, job)
    last = value['series'][-1]
    summary['final_B_over_K'][job] = {'year': last['year'], 'B_over_K': last['B_over_K']}
_, mse = output(run, 'mse_summary')
keep = ('name', 'final_B_over_K', 'mean_catch_t', 'median_catch_t', 'catch_change_percent', 'below_threshold_percent', 'trials')
summary['mse_overall'] = [{k: v for k, v in row.items() if k in keep} for row in mse['metrics']]
summary['mse_cases_B'] = [row for row in mse['cases'] if row['case'] in ('Assessment B1', 'Assessment B2')]
summary['cpue_b_effort_creep_per_year'] = output(run, 'cpue_b')[1].get('effort_creep_per_year')
summary['output_sha256'] = {job: hashlib.sha256(output(run, job)[0]).hexdigest() for job in jobs}
with open(out, 'w') as handle:
    json.dump(summary, handle, indent=1)
    handle.write('\n')
for job, value in summary['final_B_over_K'].items():
    print(job, value['year'], round(value['B_over_K'], 4))
print('unchanged outputs:', len(summary['unchanged_outputs']), 'changed:', len(summary['changed_outputs']))
