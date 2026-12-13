#!/bin/sh
# Record scheduled live checks for the page and the maintainers.
#
#   scripts/ci-status.sh pass CHECK   commit docs/live-status.json with [skip ci]
#   scripts/ci-status.sh fail CHECK   open or update one GitHub issue
#
# CHECK is "service" (weekly API request) or "live_run" (monthly hosted run).
# Uses only the built-in GITHUB_TOKEN of the workflow run.
set -eu

action=${1:?pass or fail}
check=${2:?service or live_run}
: "${GITHUB_TOKEN:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_RUN_ID:?}"
server=${GITHUB_SERVER_URL:-https://github.com}
run_url="$server/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
title="Live demonstration check failed"
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)

case "$action" in
pass)
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  remote="https://x-access-token:${GITHUB_TOKEN}@${server#https://}/${GITHUB_REPOSITORY}.git"
  branch=${GITHUB_REF_NAME:-main}
  for attempt in 1 2 3; do
    git fetch --quiet "$remote" "$branch"
    git checkout --quiet -B live-status FETCH_HEAD
    python3 - "$check" "$now" "$GITHUB_RUN_ID" "$run_url" <<'PY'
import json, sys
from pathlib import Path
check, now, run_id, run_url = sys.argv[1:]
path = Path('docs/live-status.json')
status = json.loads(path.read_text()) if path.exists() else {}
status[check] = {'checked_at': now, 'result': 'passed', 'run_id': run_id, 'run_url': run_url}
path.write_text(json.dumps(status, indent=2, sort_keys=True) + '\n')
PY
    git add docs/live-status.json
    git commit --quiet -m "Record passing $check check $now [skip ci]"
    if git push --quiet "$remote" "HEAD:$branch"; then
      echo "Recorded passing $check check in docs/live-status.json"
      exit 0
    fi
    sleep $((attempt * 5))
  done
  echo "::error::Could not push docs/live-status.json" >&2
  exit 1
  ;;
fail)
  export GH_TOKEN="$GITHUB_TOKEN"
  body="The scheduled \`$check\` check failed on $now: $run_url

Open the run log for the reason. A paused Supabase project is restored from the Supabase dashboard; then run the workflow again from the Actions tab."
  number=$(gh issue list --repo "$GITHUB_REPOSITORY" --state open --search "in:title \"$title\"" \
    --json number,title --jq "map(select(.title == \"$title\")) | .[0].number // empty")
  if [ -n "$number" ]; then
    gh issue comment "$number" --repo "$GITHUB_REPOSITORY" --body "$body"
    echo "Updated issue #$number"
  else
    gh issue create --repo "$GITHUB_REPOSITORY" --title "$title" --body "$body"
  fi
  ;;
*)
  echo "Usage: $0 pass|fail CHECK" >&2
  exit 2
  ;;
esac
