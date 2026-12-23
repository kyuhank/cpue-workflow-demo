"""Summarise the creep-0 case: B/K in the last year of each assessment and the share of
constant-catch trials below B/K = 0.2 under baseline growth.

    python3 summarise.py outputs > summary.json
"""
import json
import sys
from pathlib import Path

outputs = Path(sys.argv[1])
summary = {"B_over_K_last_year": {}, "constant_catch_baseline_below_0.2": {}}
for job in ("assessment_a1", "assessment_a2", "assessment_b1", "assessment_b2"):
    last = json.loads((outputs / f"{job}.json").read_text())["series"][-1]
    summary["B_over_K_last_year"][job] = {"year": last["year"], "B_over_K": round(last["B_over_K"], 4)}
for case in json.loads((outputs / "mse_constant.json").read_text())["cases"]:
    if case["scenario"] == "Baseline growth":
        below = round(case["below_threshold_percent"] * case["trials"] / 100)
        summary["constant_catch_baseline_below_0.2"][case["case"]] = f"{below} of {case['trials']} trials"
print(json.dumps(summary, indent=1))
