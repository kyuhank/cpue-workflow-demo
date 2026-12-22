#!/bin/sh
# Split grid points into two lanes that run side by side (one CPU each), so one
# batch job carries the stage files once for twice the points.
#
#   sh workflow/scale/run-lanes.sh p00000 p00001 ...   (from the folder holding workflow/)
set -u
here=$(dirname "$0")
first=""; second=""; i=0
for point in "$@"; do
  if [ $((i % 2)) -eq 0 ]; then first="$first $point"; else second="$second $point"; fi
  i=$((i + 1))
done
# shellcheck disable=SC2086
SCALE_OUT=out1 sh "$here/run-points.sh" $first &
lane=$!
# shellcheck disable=SC2086
SCALE_OUT=out2 sh "$here/run-points.sh" $second
status=$?
wait "$lane" || status=1
exit "$status"
