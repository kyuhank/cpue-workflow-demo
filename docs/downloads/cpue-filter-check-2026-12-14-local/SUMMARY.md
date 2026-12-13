# CPUE A effort filter at 1,000,000 hooks, local run, 2026-12-14

Two runs of the full workflow on this computer with the pinned container image,
from branch `fisher-2` (pushed as `durable-demo`). The hosted check
(`scripts/check-live.R`) was not used: it runs only what is on `main` (GitHub
Actions `live.yml` on `main`, and the deployed paper API still accepts only 0 or
1,200 hooks). The new filter value exists only on this branch, so the case was
run locally as the work item allows.

| | Baseline | CPUE A effort filter on |
|---|---|---|
| Settings | `min_hooks_a` 0 | `min_hooks_a` 1,000,000 |
| Other settings | last year 2021, growth rate 0.3, MSE on, catch buffer 0.8 | same |
| Command start | `submission` | `cpue_a` (same output folder) |
| Coordinator commit | `48cffb1723518a621f0f336465c170e2bb85a9f5` | same |
| Component pins | cpue `7d17fc5`, assessment `50412b2`, mse `bfd7066` | same |
| Image | `ghcr.io/pacificcommunity/fisheries-workflow@sha256:9dea950a713b87daad728517138bcb664a151f0f5b44a1d5370623734a5bca9d` | same |
| Workflow run | Run 001 | Run 002 |
| Jobs rerun | 22 | 14 |
| Jobs kept | 0 | 8 |

Rerun with the filter on (14): cpue_a, cpue_summary, cpue_report, prepare_a,
assessment_a1, assessment_a2, assessment_summary, assessment_report,
mse_prepare, mse_constant, mse_index, mse_buffered, mse_summary, mse_report.

Kept (8): submission, qc, database, extract, cpue_b, prepare_b, assessment_b1,
assessment_b2. Each kept record in Run 002 is identical to Run 001: the
`state.json` records are equal and every file in the eight job folders is
byte-identical (compared after the second run). `checksums.json` in each folder
lists the `output.json` SHA-256 of all 22 jobs.

## What the filter changed

The filter dropped 5 of 132 year-area-quarter cells (`sets_excluded`
0 → 5, `sets_used` 132 → 127). The dropped cells, from the
saved `extract/output.json`: 2000 25S_175E_Q3 (614,780 hooks), 2001
20S_170E_Q4 (591,137), 2011 25S_175E_Q3 (980,146), 2016 25S_175E_Q3 (961,406),
2021 20S_175E_Q3 (721,883). Every year and stratum keeps at least one cell.

CPUE A index by year (`cpue_a/output.json`, `series[].index`, first year = 1).
Values are copied from the saved files; the change columns are computed from them.

| Year | Baseline | Filter on | Change | Relative change |
|---|---|---|---|---|
| 2000 | 1 | 1 | 0 | 0% |
| 2001 | 0.809849013079972 | 0.773253870493883 | -0.0365951 | -4.519% |
| 2002 | 0.706645996818495 | 0.666374497275837 | -0.0402715 | -5.699% |
| 2003 | 0.56198101069044 | 0.529325974591406 | -0.032655 | -5.811% |
| 2004 | 0.701783794695672 | 0.660855108858011 | -0.0409287 | -5.832% |
| 2005 | 0.743713397951369 | 0.701090449371417 | -0.0426229 | -5.731% |
| 2006 | 0.90157981866098 | 0.849896111519075 | -0.0516837 | -5.733% |
| 2007 | 0.750644928433378 | 0.709029547240317 | -0.0416154 | -5.544% |
| 2008 | 0.791081765509349 | 0.746437616586247 | -0.0446441 | -5.643% |
| 2009 | 0.784520375323498 | 0.740476374716887 | -0.044044 | -5.614% |
| 2010 | 0.721551876314472 | 0.680689746618142 | -0.0408621 | -5.663% |
| 2011 | 0.551589618397061 | 0.537437399015208 | -0.0141522 | -2.566% |
| 2012 | 0.494542898879398 | 0.466967782063286 | -0.0275751 | -5.576% |
| 2013 | 0.554998926482211 | 0.52446480173896 | -0.0305341 | -5.502% |
| 2014 | 0.562365081485151 | 0.531123246703951 | -0.0312418 | -5.555% |
| 2015 | 0.535664832211238 | 0.506041619966136 | -0.0296232 | -5.53% |
| 2016 | 0.459205071271008 | 0.435377772248866 | -0.0238273 | -5.189% |
| 2017 | 0.541114883038996 | 0.510905407932164 | -0.0302095 | -5.583% |
| 2018 | 0.497443253194097 | 0.469982136598288 | -0.0274611 | -5.52% |
| 2019 | 0.437864016999258 | 0.413593894562643 | -0.0242701 | -5.543% |
| 2020 | 0.394873314945308 | 0.37186274495898 | -0.0230106 | -5.827% |
| 2021 | 0.562557778495138 | 0.538784170784586 | -0.0237736 | -4.226% |

Largest absolute change: 2006, 0.90157981866098 → 0.849896111519075 (-0.0516837).
Largest relative change: 2004, 0.701783794695672 → 0.660855108858011 (-5.832%).

Assessment cases that use CPUE A (`assessment_a1`, `assessment_a2` `output.json`;
`K` and the last `series[].B_over_K`):

| Case | K baseline (t) | K filter on (t) | Final year | B/K baseline | B/K filter on |
|---|---|---|---|---|---|
| A1 | 1029323.86023198 | 1024741.79607483 | 2021 | 0.501073513624414 | 0.496779710689145 |
| A2 | 890249.065871244 | 886799.367137008 | 2021 | 0.494905615921663 | 0.490693061053281 |

Computed changes: A1 K -4,582.06 t (-0.445%), final B/K -0.00429 (0.5011 → 0.4968);
A2 K -3,449.70 t (-0.387%), final B/K -0.00421 (0.4949 → 0.4907). The B cases
use CPUE B and are unchanged.

## Files

- `baseline/`, `cpue-update/`: `settings.json` (settings file passed to the
  run), `run.json` (jobs run and kept, as printed by the run), `checksums.json`
  (SHA-256 of each job's `output.json`), and the saved `output.json` of
  `cpue_a`, `assessment_a1` and `assessment_a2`.

## Commands

From a checkout of the commit above, with the R library in `R_LIBS`:

```sh
Rscript --vanilla scripts/run-workflow.R hydrate
Rscript --vanilla scripts/run-workflow.R run --output OUT --settings baseline/settings.json
cp -a OUT OUT-baseline
Rscript --vanilla scripts/run-workflow.R run --output OUT --settings cpue-update/settings.json --start cpue_a
```

The hosted check can be repeated with `scripts/check-live.R` (case `baseline`,
then `cpue-update`) after this branch is merged to `main` and the paper API
function is redeployed.
