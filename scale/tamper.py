"""One-byte tamper test of the record check on one workflow folder.

Flips one byte of one recorded output (the file is chosen from the point label,
so the grid covers many jobs and file types), runs scale/check_records.py, puts
the byte back and runs it again. Passes when the first check names exactly that
file and the second finds nothing.

    python3 scale/tamper.py FOLDER POINT
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

CHECK = Path(__file__).with_name("check_records.py")


def run_check(folder):
    return subprocess.run([sys.executable, str(CHECK), str(folder)], capture_output=True, text=True).stdout.strip()


def main(folder, point):
    choice = int(hashlib.sha256(point.encode()).hexdigest(), 16)
    jobs = sorted(d.name for d in folder.iterdir() if (d / "record.json").is_file())
    job = jobs[choice % len(jobs)]
    names = sorted(json.loads((folder / job / "record.json").read_text())["outputs"])
    name = names[(choice // len(jobs)) % len(names)]
    path = folder / job / name
    data = bytearray(path.read_bytes())
    offset = (choice // 7) % len(data)
    original = data[offset]
    data[offset] ^= 0x01
    path.write_bytes(bytes(data))
    tampered = run_check(folder)
    data[offset] = original
    path.write_bytes(bytes(data))
    restored = run_check(folder)
    expected = f"{job}/{name}: checksum differs from run record"
    print(json.dumps({"file": f"{job}/{name}", "offset": offset, "tampered_check": tampered, "restored_check": restored,
                      "detected": tampered == str([expected]), "restored_clean": restored == "all run records agree"}, indent=1))


if __name__ == "__main__":
    main(Path(sys.argv[1]), sys.argv[2])
