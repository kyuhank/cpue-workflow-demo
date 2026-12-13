# CPUE A effort filter on the hosted service, 2026-12-14

Two runs on the hosted service (GitHub Pages page, Supabase paper API, GitHub
Actions `live.yml` on `main`), driven by `scripts/check-live.R` from a clean
checkout of `main`.

| | Baseline | CPUE A effort filter on |
|---|---|---|
| Case (`check-live.R --case`) | `baseline` | `cpue-update` |
| Settings changed | none (filter off, `min_hooks_a` 0) | `min_hooks_a` 0 → 1200 |
| Request id | `4b2c6fee-7a94-40fa-a45b-4120dcf5f12e` | `6394c6b0-adb1-4916-827c-1e1b171ad7fc` |
| GitHub Actions run | [49159310279](https://github.com/kyuhank/fisheries-workflow-demo/actions/runs/49159310279) (success) | [49160016457](https://github.com/kyuhank/fisheries-workflow-demo/actions/runs/49160016457) (success) |
| Started (UTC) | 2026-12-13 20:23:56 | 2026-12-13 20:30:31 |
| Coordinator commit | `ddcaa2908ecde86bf2c2c24bced4c240ac3d47f4` | same |
| Workflow run | Run 001 | Run 002 |
| Jobs rerun | 22 | 14 |
| Jobs kept | 0 | 8 |
| Check result | passed | passed |

Rerun with the filter on (14): cpue_a, cpue_summary, cpue_report, prepare_a,
assessment_a1, assessment_a2, assessment_summary, assessment_report,
mse_prepare, mse_constant, mse_index, mse_buffered, mse_summary, mse_report.

Kept (8): submission, qc, database, extract, cpue_b, prepare_b, assessment_b1,
assessment_b2. Each kept record in Run 002 is identical to its Run 001 record
(same producing run, inputs and output checksums); `check-live.R` checked this
and a separate comparison of the two saved states agreed (8 of 8 identical).

Component pins: cpue `7d17fc5`, assessment `50412b2`, mse `bfd7066`. Image
config `sha256:3f2b5d1eccea99114d3e089f281bdd531cbd2f1cfd8405d4f3b68722136c0158`.

## What the filter changed

The public aggregated records have at least 466,258 hooks each, so a 1,200-hook
threshold removes no records. The CPUE A index values are identical in both
runs; the only difference in `cpue_a/output.json` is the recorded setting
`min_hooks` (0 → 1200). The 14 jobs rerun because their inputs record that
setting, not because any estimate moved. A threshold that removes records from
this data would be a change of calculation settings and was not made.

Reports and run records (`report.*`, `rendering.json`, container files) differ
between the two runs because each records its own run.

## Files

- `baseline/`, `cpue-update/`: `case.json` (request and expected plan),
  `report.json` (check result), `plan.json` (run, kept, settings and the
  `output.json` checksum of each job), `sources.json` (coordinator and component
  pins), `service-info.json` (paper API answer).
- The full event logs and result bundles stayed with the check; they are
  reproducible with the commands below.

## Commands

From a checkout of `main` at the commit above, after `make setup` and
`make hydrate-sources`:

```sh
Rscript --vanilla scripts/check-live.R --mode create --case baseline \
  --evidence OUT/create --expected-commit COMMIT --session-file PRIVATE/reader.json
Rscript --vanilla scripts/check-live.R --mode execute --case baseline \
  --evidence OUT/baseline --expected-commit COMMIT --session-file PRIVATE/reader.json
Rscript --vanilla scripts/check-live.R --mode execute --case cpue-update \
  --evidence OUT/cpue-update --expected-commit COMMIT --session-file PRIVATE/reader.json
```

The session file holds a temporary reader token and is not published.
