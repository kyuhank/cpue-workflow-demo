"""Compare a baseline and a filter-on run folder of the demo (1.16.0)."""
import hashlib, json, os, sys
base, filt, prev, out = sys.argv[1:5]
def tree(d):
    r = {}
    for root, _, files in os.walk(d):
        for f in files:
            p = os.path.join(root, f)
            r[os.path.relpath(p, d)] = hashlib.sha256(open(p, 'rb').read()).hexdigest()
    return r
jobs = sorted(j for j in os.listdir(filt) if os.path.isdir(os.path.join(filt, j)) and not j.startswith("."))
res = {"kept": [], "rerun": [], "output_sha256": {}}
for j in jobs:
    a, b = tree(os.path.join(base, j)), tree(os.path.join(filt, j))
    (res["kept"] if a == b else res["rerun"]).append(j)
    res["output_sha256"][j] = {"baseline": a.get("output.json"), "filter": b.get("output.json")}
st = json.load(open(os.path.join(filt, "state.json")))
res["run_id"] = st.get("last_plan", {}).get("run_id") if isinstance(st.get("last_plan"), dict) else None
o = json.load(open(os.path.join(filt, "cpue_a", "output.json")))
res["cpue_a_sets_used"] = o.get("sets_used"); res["cpue_a_sets_excluded"] = o.get("sets_excluded")
for case in ("assessment_a1", "assessment_a2", "assessment_b1", "assessment_b2"):
    for lab, d in (("baseline", base), ("filter", filt)):
        x = json.load(open(os.path.join(d, case, "output.json")))
        res.setdefault("assessment", {}).setdefault(case, {})[lab] = {"K": x.get("K"), "final_B_over_K": x["series"][-1].get("B_over_K") if x.get("series") else None}
if os.path.exists(prev):
    p = json.load(open(prev))
    res["vs_1.15.1_filter_run"] = {j: (p.get(j) == res["output_sha256"][j]["filter"]) if isinstance(p.get(j), str) else None for j in ("cpue_a", "prepare_a", "assessment_a1", "assessment_a2")}
json.dump(res, open(out, "w"), indent=1)
print(len(res["rerun"]), "rerun;", len(res["kept"]), "kept;", res.get("vs_1.15.1_filter_run"), res["cpue_a_sets_used"], res["cpue_a_sets_excluded"])
