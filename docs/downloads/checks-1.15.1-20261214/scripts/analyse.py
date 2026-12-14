import json, hashlib, os, sys, filecmp
S, W, E = sys.argv[1:4]
def load(p): return json.load(open(p))
def sha(p): return hashlib.sha256(open(p,'rb').read()).hexdigest()
def tree(d):
    out = {}
    for root,_,files in os.walk(d):
        for f in files:
            p = os.path.join(root,f); out[os.path.relpath(p,d)] = sha(p)
    return out
B, C, Y = S+'/OUT-baseline', S+'/OUT', S+'/OUT-baseline-for-year'
sb, sc, sy = load(B+'/state.json'), load(C+'/state.json'), load(Y+'/state.json')
cr, yr = load(S+'/cpue.stdout'), load(S+'/year.stdout')
res = {}
# 1. kept identity
kept = {}
for k in cr['retained']:
    rec_eq = sb['records'][k] == sc['records'][k]
    tb, tc = tree(B+'/'+k), tree(C+'/'+k)
    kept[k] = {'label': sc['records'][k]['run_id'], 'record_equal': rec_eq, 'files': len(tb), 'files_identical': tb == tc}
res['cpue_kept'] = kept
res['cpue_rerun'] = {k: sc['records'][k]['run_id'] for k in cr['run']}
res['baseline_labels'] = {k: sb['records'][k]['run_id'] for k in sb['records']}
res['cpue_round'] = cr['run_id']; res['baseline_round'] = load(S+'/baseline.stdout')['run_id']
a0, a1 = load(B+'/cpue_a/output.json'), load(C+'/cpue_a/output.json')
res['cpue_a_rows'] = {f: [a0[f], a1[f]] for f in ['sets_used','sets_excluded','rows_included','rows_excluded','min_hooks']}
rows = []
for s0, s1 in zip(a0['series'], a1['series']):
    assert s0['year']==s1['year']; d = s1['index']-s0['index']
    rows.append([s0['year'], s0['index'], s1['index'], d, d/s0['index']])
with open(E+'/cpue_a_index.csv','w') as f:
    f.write('year,baseline,filter_on,change,relative_change\n')
    for r in rows: f.write('%d,%r,%r,%.7g,%.7g\n' % tuple(r))
ab = max(rows, key=lambda r: abs(r[3])); rl = max(rows, key=lambda r: abs(r[4]))
res['largest_abs'] = ab; res['largest_rel'] = rl
ass = {}
for k in ['assessment_a1','assessment_a2']:
    o0, o1 = load(B+'/'+k+'/output.json'), load(C+'/'+k+'/output.json')
    ass[k] = {'K': [o0['K'], o1['K']], 'final_year': [o0['series'][-1]['year'], o1['series'][-1]['year']],
              'B_over_K_final': [o0['series'][-1]['B_over_K'], o1['series'][-1]['B_over_K']]}
res['assessment_A'] = ass
# docs/example comparison
ex = {}
for k in sb['records']:
    p = W+'/docs/example/'+k+'/output.json'
    ex[k] = os.path.exists(p) and filecmp.cmp(B+'/'+k+'/output.json', p, shallow=False)
res['baseline_vs_docs_example_identical'] = ex
res['checksums_baseline'] = {k: sha(B+'/'+k+'/output.json') for k in sb['records']}
res['checksums_cpue_update'] = {k: sha(C+'/'+k+'/output.json') for k in sc['records']}
# 2. year
ys = {}
for k in sy['records']:
    o = load(Y+'/'+k+'/output.json'); yrs=set()
    def walk(x):
        if isinstance(x, dict):
            if isinstance(x.get('year'), int): yrs.add(x['year'])
            for v in x.values(): walk(v)
        elif isinstance(x, list):
            for v in x: walk(v)
    walk(o)
    ys[k] = [min(yrs), max(yrs)] if yrs else None
res['year_run'] = {'round': yr['run_id'], 'run': len(yr['run']), 'kept': len(yr['retained']),
   'labels': {k: sy['records'][k]['run_id'] for k in yr['run']}, 'settings': sy['settings'], 'year_range_by_job': ys}
json.dump(res, open(E+'/results.json','w'), indent=1)
json.dump(res['checksums_baseline'], open(E+'/checksums-baseline.json','w'), indent=1)
json.dump(res['checksums_cpue_update'], open(E+'/checksums-cpue-update.json','w'), indent=1)
print(json.dumps({k:v for k,v in res.items() if not k.startswith('checksums')}, indent=0)[:6000])
