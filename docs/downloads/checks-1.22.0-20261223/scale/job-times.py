"""Per-job process times of the full runs in the scale test, overall and by cluster.

    python3 job-times.py results > job-times.json   (results: unpacked results.tar.gz)

Batches 01 to 09 ran on one cluster and 10 to 18 on the other.
"""
import json
import statistics
import sys
from pathlib import Path


def summary(values):
    return {"jobs": len(values), "median": round(statistics.median(values), 2),
            "min": round(min(values), 2), "max": round(max(values), 2)}


results = Path(sys.argv[1])
times = {"all": {"total": [], "rendering": []}, "batches 01-09": {"total": [], "rendering": []},
         "batches 10-18": {"total": [], "rendering": []}}
for fresh in sorted(results.glob("batch-*/out*/p*/fresh.json")):
    batch = int(fresh.parts[-4].split("-")[1])
    batches = "batches 01-09" if batch <= 9 else "batches 10-18"
    for job in json.loads(fresh.read_text())["jobs"].values():
        for group in ("all", batches):
            times[group]["total"].append(job["calculation_seconds"] + job["rendering_seconds"])
            times[group]["rendering"].append(job["rendering_seconds"])
print(json.dumps({group: {kind: summary(v) for kind, v in kinds.items()} for group, kinds in times.items()},
                 indent=1))
