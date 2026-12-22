"""Summarise one workflow output folder in a few kilobytes for the grid check.

Keeps, per job: run label, recorded settings, the output checksum in the record
and of the file on disk, the input checksums, and the times of the job's
calculation and report processes from their receipts (process-inside-job.json,
process-render.json; null when a receipt is missing). Also keeps the workflow
settings and record keys in state.json.

    python3 scale/summarise.py FOLDER > summary.json
"""
from datetime import datetime
import hashlib
import json
import sys
from pathlib import Path


def seconds(receipt):
    if not receipt.is_file():
        return None
    process = json.loads(receipt.read_text())
    if not process.get("started_at") or not process.get("finished_at"):
        return None
    start, end = (datetime.fromisoformat(process[key].replace("Z", "+00:00")) for key in ("started_at", "finished_at"))
    return (end - start).total_seconds()


def job_summary(folder, record):
    return {
        "run_id": record["run_id"],
        "settings": record.get("settings", {}),
        "output_recorded": record["outputs"]["output.json"],
        "output_on_disk": hashlib.sha256((folder / "output.json").read_bytes()).hexdigest(),
        "inputs": {producer: link["checksum"] for producer, link in record.get("inputs", {}).items()},
        "calculation_seconds": seconds(folder / "process-inside-job.json"),
        "rendering_seconds": seconds(folder / "process-render.json"),
    }


def main(folder):
    state = json.loads((folder / "state.json").read_text())
    jobs = {d.name: job_summary(d, json.loads((d / "record.json").read_text()))
            for d in sorted(folder.iterdir()) if (d / "record.json").is_file()}
    print(json.dumps({"settings": state["settings"], "state_records": sorted(state["records"]),
                      "state_matches_records": all(state["records"][key] == json.loads((folder / key / "record.json").read_text())
                                                   for key in state["records"] if (folder / key / "record.json").is_file()),
                      "jobs": jobs}, indent=1, sort_keys=True))


if __name__ == "__main__":
    main(Path(sys.argv[1]))
