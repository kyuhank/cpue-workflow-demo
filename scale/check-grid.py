"""Check the collected scale-test results against the grid and the job graph.

Expectations come from the grid, workflow/jobs.json and the table below of which
job records which setting; none comes from the coordinator's own plan.

    python3 scale/check-grid.py RESULTS > grid-check.json   (RESULTS holds */out*/<point>/)
"""
from collections import defaultdict
import json
import statistics
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
# Workflow setting -> the jobs that record it, and under which name.
SETTING_FIELDS = {
    "last_year": {"submission": "last_year"},
    "min_hooks_a": {"cpue_a": "min_hooks"},
    "effort_creep_b": {"cpue_b": "effort_creep"},
    "growth_rate_2": {"assessment_a2": "r", "assessment_b2": "r"},
    "mse_buffer": {"mse_buffered": "buffer"},
}


def graph():
    jobs = json.loads((ROOT / "workflow/jobs.json").read_text())["jobs"]
    parents = {job["key"]: list(job["parents"]) for job in jobs}
    children = defaultdict(set)
    for key, ps in parents.items():
        for p in ps:
            children[p].add(key)
    return parents, children


def closure(start, links):
    seen, todo = set(start), list(start)
    while todo:
        for nxt in links.get(todo.pop(), ()):
            if nxt not in seen:
                seen.add(nxt)
                todo.append(nxt)
    return seen


def load(path):
    """Read a result file; a missing or broken one is a problem of its point, not a crash."""
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError) as error:
        raise ResultError(f"{path.parent.name}/{path.name}: {error}") from error


class ResultError(Exception):
    pass


def folder_problems(summary, settings, keys):
    problems = []
    if set(summary["jobs"]) != keys or set(summary["state_records"]) != keys:
        return ["records missing or extra"]
    if not summary["state_matches_records"]:
        problems.append("state.json differs from records")
    if summary["settings"] != settings:
        problems.append("workflow settings differ from the grid")
    for setting, fields in SETTING_FIELDS.items():
        for job, name in fields.items():
            if summary["jobs"][job]["settings"].get(name) != settings[setting]:
                problems.append(f"{job} records {name}={summary['jobs'][job]['settings'].get(name)}, grid {settings[setting]}")
    return problems


def check_point(point, d, keys, children, report, fresh, changed):
    """Check one grid point's two folders, its tamper test and its rerun."""
    pid = point["id"]
    times = dict(line.split(": ", 1) for line in (d / "times.txt").read_text().split("\n") if ": " in line)
    if times.get("fresh_exit") != "0" or times.get("changed_exit") != "0":
        report["problems"].append(f"{pid}: run exit {times}")
        return
    changed_settings = dict(point["settings"], **{point["change"]["setting"]: point["change"]["to"]})
    before, after = load(d / "fresh.json"), load(d / "changed.json")
    complete = True
    for name, summary, settings in (("fresh", before, point["settings"]), ("changed", after, changed_settings)):
        problems = folder_problems(summary, settings, keys)
        report["problems"] += [f"{pid} {name}: {p}" for p in problems]
        complete = complete and "records missing or extra" not in problems
        check = d / f"{name}-check.txt"
        if not check.is_file() or check.read_text().strip() != "all run records agree":
            report["problems"].append(f"{pid} {name}: record check failed")
    if not complete:
        return
    fresh[pid], changed[pid] = before, after
    tamper = load(d / "tamper.json")
    report["tamper_files"].add(tamper.get("file"))
    if not (tamper.get("detected") and tamper.get("restored_clean")):
        report["problems"].append(f"{pid}: tamper test {tamper}")
    expected = closure(SETTING_FIELDS[point["change"]["setting"]], children)
    observed = {k for k in keys if before["jobs"][k]["run_id"] != after["jobs"][k]["run_id"]}
    planned = set(load(d / "plan.json")["run"])
    if not expected == observed == planned:
        report["problems"].append(f"{pid}: reruns expected {sorted(expected)}, planned {sorted(planned)}, observed {sorted(observed)}")
    for k in keys - observed:
        if before["jobs"][k] != after["jobs"][k]:
            report["problems"].append(f"{pid}: kept job {k} changed")
    report["reruns"][point["change"]["setting"]].append((len(expected), len(observed)))
    point["_times"] = times


def main(results):
    grid = load(ROOT / "scale/grid.json")
    parents, children = graph()
    keys = set(parents)
    found = defaultdict(list)
    for d in results.glob("*/out*/*"):
        if (d / "times.txt").is_file():
            found[d.name].append(d)
    report = {"points": len(grid["points"]), "points_found": len(found), "problems": [], "reruns": defaultdict(list),
              "tamper_files": set(), "distinct_outputs": {}}
    report["problems"] += [f"{pid}: results in {len(ds)} folders" for pid, ds in found.items() if len(ds) > 1]
    found = {pid: ds[0] for pid, ds in found.items() if len(ds) == 1}
    fresh, changed = {}, {}
    for point in grid["points"]:
        pid = point["id"]
        if pid not in found:
            report["problems"].append(f"{pid}: no single result")
            continue
        try:
            check_point(point, found[pid], keys, children, report, fresh, changed)
        except ResultError as error:
            report["problems"].append(f"{pid}: {error}")
            fresh.pop(pid, None)
            changed.pop(pid, None)
            point.pop("_times", None)

    for point in grid["points"]:
        pid, nb = point["id"], point["neighbour"]
        if pid in changed and nb in fresh:
            differ = [k for k in keys if changed[pid]["jobs"][k]["output_on_disk"] != fresh[nb]["jobs"][k]["output_on_disk"]]
            if differ:
                report["problems"].append(f"{pid}: selective rerun differs from fresh {nb} in {differ}")
    for job in sorted(keys):
        upstream = closure([job], parents)
        relevant = [s for s, fields in SETTING_FIELDS.items() if upstream & set(fields)]
        by_combination = defaultdict(set)
        for p in grid["points"]:
            if p["id"] in fresh:
                by_combination[tuple(p["settings"][s] for s in relevant)].add(fresh[p["id"]]["jobs"][job]["output_on_disk"])
        outputs = set().union(*by_combination.values()) if by_combination else set()
        report["distinct_outputs"][job] = {"outputs": len(outputs), "setting_combinations": len(by_combination)}
        # One output per combination of upstream settings (same settings, same bytes), and a
        # different output for each combination (every upstream setting reaches the job).
        if any(len(o) != 1 for o in by_combination.values()):
            report["problems"].append(f"{job}: one combination of upstream settings gave different outputs")
        if len(outputs) != len(by_combination):
            report["problems"].append(f"{job}: {len(outputs)} distinct outputs for {len(by_combination)} setting combinations")
    timing = []
    for point in grid["points"]:
        if "_times" not in point:
            continue
        jobs = fresh[point["id"]]["jobs"].values()
        if any(j["calculation_seconds"] is None or j["rendering_seconds"] is None for j in jobs):
            report["problems"].append(f"{point['id']}: a process receipt is missing")
            continue
        inside = sum(j["calculation_seconds"] + j["rendering_seconds"] for j in jobs)
        wall = int(point["_times"]["fresh_ms"]) / 1000
        timing.append({"wall": wall, "inside_jobs": inside, "outside_per_job": (wall - inside) / len(keys),
                       "changed_wall": int(point["_times"]["changed_ms"]) / 1000})
    stamps = []
    for info in results.glob("*/out*/job-info.txt"):
        lines = dict(line.split(": ", 1) for line in info.read_text().split("\n") if ": " in line)
        if "started" in lines and "finished" in lines:
            stamps += [datetime.fromisoformat(lines["started"].replace("Z", "+00:00")),
                       datetime.fromisoformat(lines["finished"].replace("Z", "+00:00"))]
    summary = lambda xs: {"median": round(statistics.median(xs), 2), "min": round(min(xs), 2), "max": round(max(xs), 2)} if xs else None
    report.update({
        "jobs_per_workflow": len(keys),
        "job_runs_fresh": len(fresh) * len(keys),
        "job_runs_changed": sum(o for runs in report["reruns"].values() for _, o in runs),
        "reruns": {s: {"points": len(r), "expected": sorted({e for e, _ in r}), "observed": sorted({o for _, o in r})}
                   for s, r in report["reruns"].items()},
        "tamper_files": len(report["tamper_files"]),
        "distinct_computations": sum(v["outputs"] for v in report["distinct_outputs"].values()),
        "workflow_seconds": summary([t["wall"] for t in timing]),
        "inside_job_seconds_per_workflow": summary([t["inside_jobs"] for t in timing]),
        # Upper bound: also holds child processes that keep no receipt (the first submission
        # run before the QC return, image and software probes) and the coordinator's R start.
        "coordinator_seconds_per_job_upper_bound": summary([t["outside_per_job"] for t in timing]),
        "changed_workflow_seconds": summary([t["changed_wall"] for t in timing]),
        "grid_wall_minutes": round((max(stamps) - min(stamps)).total_seconds() / 60, 1) if stamps else None,
    })
    print(json.dumps(report, indent=1, default=sorted))
    return 1 if report["problems"] or report["points_found"] != report["points"] else 0


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1])))
