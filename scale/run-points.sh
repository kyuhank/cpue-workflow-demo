#!/bin/sh
# Run grid points inside the pinned image, one after another, in process mode.
# For each point: a full workflow run with one worker, then the point's one setting
# change rerun from the last job (the planner decides what reruns), then the record
# check on both folders and a one-byte tamper test. Heavy folders are summarised
# and removed; results go to $SCALE_OUT/<point>/ (default out/), packed in $SCALE_OUT.tar.gz.
#
#   sh workflow/scale/run-points.sh p00000 p00001 ...   (from the folder holding workflow/)
set -u
here=$(pwd)
scale="$here/workflow/scale"
export PAPER_RUNTIME=process
export PAPER_RUNTIME_DECLARED_IMAGE="${DECLARED_IMAGE:?}"
[ -d "$here/hostlib" ] && export R_LIBS_USER="$here/hostlib"
out_root="$here/${SCALE_OUT:-out}"
mkdir -p "$out_root"
{ echo "host_cpus: $(nproc)"; echo "started: $(date -u +%Y-%m-%dT%H:%M:%SZ)"; } > "$out_root/job-info.txt"
failed=0
for point in "$@"; do
  o="$out_root/$point"; w="$here/work/$point"
  mkdir -p "$o" "$w"
  python3 - "$scale/grid.json" "$point" "$o" <<'PY'
import json, sys
grid, point, out = sys.argv[1:]
p = next(p for p in json.load(open(grid))["points"] if p["id"] == point)
json.dump(p["settings"], open(f"{out}/settings.json", "w"))
json.dump(dict(p["settings"], **{p["change"]["setting"]: p["change"]["to"]}), open(f"{out}/changed-settings.json", "w"))
PY
  cd "$here/workflow"
  start=$(date +%s%N)
  Rscript --vanilla scripts/run-workflow.R run --runtime process --max-workers 1 \
    --output "$w/fresh" --settings "$o/settings.json" > "$o/fresh-run.json" 2> "$o/fresh-run.log"
  echo "fresh_exit: $?" > "$o/times.txt"
  echo "fresh_ms: $(( ($(date +%s%N) - start) / 1000000 ))" >> "$o/times.txt"
  python3 "$scale/summarise.py" "$w/fresh" > "$o/fresh-before-change.json"
  cp -r "$w/fresh" "$w/changed"
  Rscript --vanilla scripts/run-workflow.R plan --start mse_report --output "$w/changed" \
    --settings "$o/changed-settings.json" > "$o/plan.json" 2> "$o/plan.log"
  start=$(date +%s%N)
  Rscript --vanilla scripts/run-workflow.R run --runtime process --max-workers 1 --start mse_report \
    --output "$w/changed" --settings "$o/changed-settings.json" > "$o/changed-run.json" 2> "$o/changed-run.log"
  echo "changed_exit: $?" >> "$o/times.txt"
  echo "changed_ms: $(( ($(date +%s%N) - start) / 1000000 ))" >> "$o/times.txt"
  cd "$here"
  for folder in fresh changed; do
    python3 "$scale/summarise.py" "$w/$folder" > "$o/$folder.json"
    python3 "$scale/check_records.py" "$w/$folder" > "$o/$folder-check.txt" 2>&1
  done
  python3 "$scale/tamper.py" "$w/fresh" "$point" > "$o/tamper.json" 2>&1
  tail -c 4000 "$o/fresh-run.log" > "$o/fresh-run.tail"; tail -c 4000 "$o/changed-run.log" > "$o/changed-run.tail"
  rm -f "$o/fresh-run.log" "$o/changed-run.log"
  grep -q "_exit: [^0]" "$o/times.txt" && failed=$((failed + 1))
  rm -rf "$w"
  echo "$point done $(date -u +%H:%M:%S)" >> "$out_root/job-info.txt"
done
echo "finished: $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$out_root/job-info.txt"
echo "points_failed: $failed" >> "$out_root/job-info.txt"
tar czf "$out_root.tar.gz" -C "$here" "${SCALE_OUT:-out}"
[ "$failed" -eq 0 ]
