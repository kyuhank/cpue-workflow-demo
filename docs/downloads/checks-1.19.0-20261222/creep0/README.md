# Check case: CPUE B without effort creep

CPUE model B assumes that the fishing power of a hook rises by 1% a year. This
case sets that rate to 0 and reruns the workflow, to show how much of the gap
between the A and B assessments comes from the assumption. The rate is fixed in
code, not a setting, so the case needs a check commit of the CPUE repository
and a check commit of the coordinator that pins it. Neither commit is pushed.

## Files

- `cpue.patch`: sets `effort_creep` to 0 in `jobs/cpue_b/run.R` (CPUE
  repository at 54dc372).
- `coordinator.patch`: the same value in `R/workflow.R` (coordinator at
  d7e9ee2). `apply.sh` also re-pins the CPUE commit and the checksum of
  `jobs/cpue_b/run.R`.
- `apply.sh`: clones the four repositories at their commits, applies both
  patches, makes the two check commits, fetches the pinned sources from the
  clones and runs all 22 jobs.
- `summarise.py`: writes `summary.json` from the run's `output.json` files.
- `outputs/`: the `output.json` of every job; `records.json`: the commits,
  settings, input checksums and output checksum of every run record;
  `summary.json`: final B/K and the MSE results.

## Commands

```bash
sh apply.sh /path/to/new-folder
python3 -I summarise.py /path/to/new-folder/run ../../../example summary.json
```

`apply.sh` needs git, R with the host packages, Python 3 and Docker, as for
`make run`. A second argument names another place that holds the repositories
as `cpue-workflow-<name>`.

## Result (22 December 2026)

All 22 jobs ran. The 8 outputs that do not depend on CPUE B are
byte-identical to the saved example; 14 changed. Final B/K in 2021 is 0.4845
(B1) and 0.4792 (B2), against 0.398 and 0.394 with creep; A1 (0.5011) and A2
(0.4949) do not change. Under the constant-catch rule with baseline growth,
B/K falls below 0.2 in 25% of the 20 trials from B1 and from B2. Every number
in `summary.json` equals the earlier run of this case recorded in
`../updates.json` (`c119`).
