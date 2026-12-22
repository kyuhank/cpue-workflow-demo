"""Compare update runs with the 1.19.0 baseline run, from output.json and record.json files."""
import json, os, hashlib, sys
R = sys.argv[1]
def j(run, job): return json.load(open(f'{R}/{run}/{job}/output.json'))
def raw(run, job, f): return open(f'{R}/{run}/{job}/{f}', 'rb').read()
jobs = sorted(d for d in os.listdir(f'{R}/r119') if os.path.exists(f'{R}/r119/{d}/output.json'))
out = {}
for run in ['c119', 'y119']:
    st = json.load(open(f'{R}/{run}/state.json'))
    r = {'settings': st.get('settings'),
         'output_changed': [k for k in jobs if raw('r119', k, 'output.json') != raw(run, k, 'output.json')],
         'records_kept': [k for k in jobs if raw('r119', k, 'record.json') == raw(run, k, 'record.json')],
         'assessments': {}, 'mse_overall': {}, 'mse_cases_B': {}}
    for case in ['assessment_a1', 'assessment_a2', 'assessment_b1', 'assessment_b2']:
        for lab, rr in (('baseline', 'r119'), ('update', run)):
            x = j(rr, case); s = x.get('series') or []
            r['assessments'].setdefault(case, {})[lab] = {'K': x.get('K'), 'last_year': s[-1].get('year') if s else None,
                                                          'final_B_over_K': s[-1].get('B_over_K') if s else None}
    for lab, rr in (('baseline', 'r119'), ('update', run)):
        m = j(rr, 'mse_summary')
        r['mse_overall'][lab] = [{k: v for k, v in x.items() if k in ('name', 'final_B_over_K', 'mean_catch_t', 'median_catch_t', 'catch_change_percent', 'below_threshold_percent', 'trials')} for x in m['metrics']]
        r['mse_cases_B'][lab] = [x for x in m['cases'] if x['case'] in ('Assessment B1', 'Assessment B2')]
    r['cpue_b_effort_creep'] = {'baseline': j('r119', 'cpue_b').get('effort_creep_per_year'), 'update': j(run, 'cpue_b').get('effort_creep_per_year')}
    out[run] = r
json.dump(out, open(sys.argv[2], 'w'), indent=1)
for run, r in out.items():
    print('=====', run, r['settings'], 'creep', r['cpue_b_effort_creep'])
    print('output changed:', r['output_changed']); print('records kept:', len(r['records_kept']), r['records_kept'])
    for c, v in r['assessments'].items(): print(c, {k: (round(x['final_B_over_K'], 3), x['last_year'], round(x['K'])) for k, x in v.items()})
    for lab in ('baseline', 'update'): print(lab, [(x['name'], round(x['final_B_over_K'], 3), round(x['mean_catch_t']), x['below_threshold_percent']) for x in r['mse_overall'][lab]])
