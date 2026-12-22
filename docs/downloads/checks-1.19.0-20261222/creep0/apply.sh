#!/bin/sh
# Build the check case "CPUE B without effort creep" in a new folder and run it.
# Usage: sh apply.sh WORK [SOURCE]
#   WORK    a new, empty folder for the clones and the run
#   SOURCE  where the four repositories are (default https://github.com/kyuhank);
#           each must be reachable as SOURCE/cpue-workflow-<name>
# Needs git, R with the host packages, Python 3 and Docker, as for `make run`.
# The check commits stay in WORK; nothing is pushed.
set -eu
WORK=$1
SOURCE=${2:-https://github.com/kyuhank}
HERE=$(cd "$(dirname "$0")" && pwd)
COORDINATOR=d7e9ee26e43a8f7cdc9e70ba073d6aa55cd39178
CPUE=54dc3728b8434442faa52cfc5f9d58889ef114d3
ASSESSMENT=82b206dce4b55ba9ff7e4f941e5e272a8ea77c56
MSE=7ac83a3124e3120e465692ef565e9c957c51da84
mkdir "$WORK"
cd "$WORK"
for pair in cpue:$CPUE assessment:$ASSESSMENT mse:$MSE demo:$COORDINATOR; do
  name=${pair%%:*}; commit=${pair#*:}
  git clone --quiet "$SOURCE/cpue-workflow-$name" "cpue-workflow-$name"
  git -C "cpue-workflow-$name" checkout --quiet "$commit"
done
git -C cpue-workflow-cpue apply "$HERE/cpue.patch"
git -C cpue-workflow-cpue commit --quiet -am "Check case: CPUE B without effort creep"
CHECK=$(git -C cpue-workflow-cpue rev-parse HEAD)
cd cpue-workflow-demo
git apply "$HERE/coordinator.patch"
python3 - "$CPUE" "$CHECK" ../cpue-workflow-cpue/jobs/cpue_b/run.R <<'PY'
import hashlib, json, sys
old, new, path = sys.argv[1:]
digest = hashlib.sha256(open(path, 'rb').read()).hexdigest()
for name in ('source-lock.template.json', 'source-files.sha256.json'):
    data = json.load(open(name))
    cpue = data['repositories']['cpue']
    assert cpue['commit'] == old, name
    cpue['commit'] = new
    if 'files' in cpue:
        cpue['files']['jobs/cpue_b/run.R'] = digest
    open(name, 'w').write(json.dumps(data, indent=2) + '\n')
PY
git commit --quiet -am "Check case: pin CPUE B without effort creep"
Rscript --vanilla scripts/run-workflow.R hydrate --local-root "$WORK"
Rscript --vanilla scripts/run-workflow.R run --output "$WORK/run"
