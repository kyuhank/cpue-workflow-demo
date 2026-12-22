import hashlib, json, sys
from pathlib import Path

def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def check(example):
    records = {d.name: json.loads((d / "record.json").read_text())
               for d in sorted(example.iterdir()) if (d / "record.json").is_file()}
    problems = []
    for job, record in records.items():
        for name, expected in record["outputs"].items():
            if sha256(example / job / name) != expected:
                problems.append(f"{job}/{name}: checksum differs from run record")
        for producer, link in record.get("inputs", {}).items():
            if link["checksum"] != records[producer]["outputs"]["output.json"]:
                problems.append(f"{job}: input from {producer} differs from its producer")
    return problems

print(check(Path(sys.argv[1])) or "all run records agree")
