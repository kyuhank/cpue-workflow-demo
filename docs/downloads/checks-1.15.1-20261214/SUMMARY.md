# Re-pin checks at version 1.15.1, local runs, 2026-12-14

Evidence for re-pinning the paper to version 1.15.1 of the fisheries workflow
demo. All runs were on this computer with the pinned container image. Numbers
below are copied from the saved files named in each section (`results.json`,
`cpue_a_index.csv` and the saved `output.json` copies).

| | |
|---|---|
| Coordinator commit | `289e5110acdf9b9e764e2487a29fdef7864368d6` (main, "archive 1.15.1"; `build-info.json` version 1.15.1) |
| Component pins (`source-lock.json` after hydration) | cpue `599453aa5e446f430c9d2c6d2d080d6a62d92ca7`, assessment `a5a79eb94bb7e9d7f0651b6e049835d7028e8863`, mse `07d19c614437eaf56ca923ab075da1a82080551f` |
| Image | `ghcr.io/pacificcommunity/fisheries-workflow@sha256:9dea950a713b87daad728517138bcb664a151f0f5b44a1d5370623734a5bca9d` (local image ID `sha256:3f2b5d1eccea99114d3e089f281bdd531cbd2f1cfd8405d4f3b68722136c0158`) |
| Host R | 4.6.2, `R_LIBS=/home/kyuhank/R/library`, `R_PROFILE_USER=/dev/null` |
| Worktree | `fisheries-workflow-demo-worktrees/repin-1.15.1` (detached at 289e511) |

## Commands

From the worktree, with `R_LIBS=/home/kyuhank/R/library R_PROFILE_USER=/dev/null`.
`OUT` was a scratch folder outside the worktree. All exit codes were 0.

```sh
make hydrate-sources                                                    # exit 0
Rscript --vanilla scripts/run-workflow.R run --output OUT --settings baseline/settings.json            # exit 0, 2 min 6 s
cp -a OUT OUT-baseline
cp -a OUT OUT-year
Rscript --vanilla scripts/run-workflow.R run --output OUT --settings cpue-update/settings.json --start cpue_a   # exit 0
Rscript --vanilla scripts/run-workflow.R run --output OUT-year --settings last-year-2022/settings.json          # exit 0
python3 scripts/analyse.py <scratch> <worktree> <this folder>          # writes results.json, cpue_a_index.csv, checksums-*.json
```

## 1. CPUE A effort filter (1,000,000 hooks)

Same settings and steps as `docs/downloads/cpue-filter-check-2026-12-14-local/SUMMARY.md`:
baseline `{"last_year":2021,"min_hooks_a":0,"growth_rate_2":0.3,"mse":true,"mse_buffer":0.8}`,
then `min_hooks_a` 1000000 with `--start cpue_a` in the same output folder.

| | Baseline | Filter on |
|---|---|---|
| Round (`run.json` `run_id`) | Round 1 | Round 2 |
| Jobs rerun | 22 (Run 01-22 (round 1)) | 14 (Run 23-36 (round 2)) |
| Jobs kept | 0 | 8 |

Rerun (label in round 2): cpue_a Run 23, prepare_a Run 24, cpue_summary Run 25,
assessment_a1 Run 26, assessment_a2 Run 27, cpue_report Run 28,
assessment_summary Run 29, mse_prepare Run 30, assessment_report Run 31,
mse_constant Run 32, mse_index Run 33, mse_buffered Run 34, mse_summary Run 35,
mse_report Run 36 (all "(round 2)").

Kept, with their baseline labels: submission Run 01, qc Run 02, database Run 03,
extract Run 04, cpue_b Run 06, prepare_b Run 08, assessment_b1 Run 12,
assessment_b2 Run 13 (all "(round 1)"). For each kept job the `state.json`
record after round 2 equals the baseline record, and every file in its job
folder is byte-identical to the baseline copy (75-78 files per job; SHA-256 of
every file compared; `results.json` `cpue_kept`).

Records dropped (`cpue_a/output.json`): `sets_used` 132 -> 127,
`sets_excluded` 0 -> 5 (`rows_included`/`rows_excluded` the same).

CPUE A index (`cpue_a_index.csv`, first year = 1, 22 years).
Largest absolute change: 2006, 0.90157981866098 -> 0.849896111519075 (-0.0516837).
Largest relative change: 2004, 0.701783794695672 -> 0.660855108858011 (-5.832%).
All years 2001-2021 decrease, by 2.566% (2011) to 5.832% (2004).

Assessment cases using CPUE A (`K`, last `series[].B_over_K`):

| Case | K baseline (t) | K filter on (t) | Final year | B/K baseline | B/K filter on |
|---|---|---|---|---|---|
| A1 | 1029323.86023198 | 1024741.79607483 | 2021 | 0.501073513624414 | 0.496779710689145 |
| A2 | 890249.065871244 | 886799.367137008 | 2021 | 0.494905615921663 | 0.490693061053281 |

These numbers equal those of the earlier check at 48cffb1; only the run labels
changed to the new scheme.

Saved example: all 22 baseline `output.json` files equal `docs/example/<job>/output.json`
of 289e511 byte for byte (`results.json` `baseline_vs_docs_example_identical`).
The saved example's records name source commit 7c80d10 ("Set version 1.15.1"),
an ancestor of 289e511.

## 2. Last data year 2022

Full run with `last_year` 2022 (other settings as baseline), started on a copy
of the 2021 baseline folder, as the interface would. Round 2: 22 jobs rerun
(Run 23-44 (round 2)), 0 kept (`last-year-2022/run.json`). Years in the outputs
(`results.json` `year_run.year_range_by_job`): 2000-2022 for the data, CPUE and
assessment jobs; MSE projections 2023-2037; qc and mse_prepare outputs carry no
year field.

## 3. Supplement Figure S1 at 1.15.1

Captured from `docs/offline.html` of 289e511 served by `python3 -m http.server`
on 127.0.0.1, at 1280 x 720 CSS px, device scale 3.4 (settings of
`scripts/capture-publication.py`), Chrome for Testing 159.0.8154.6. Script:
`scripts/capture-figure-s1.py`. Over HTTP the page opens in Live run mode, so the
script selects "View example"; its one request to the hosted paper API was
blocked (`figure-s1/capture-requests.json`), and the page then shows a "live
service is unavailable" notice above the workspace, outside the cropped panels.
The figure was rebuilt with a copy of the paper's
`scripts/build-orchestration-figure.R` changed only as in
`figure-s1/build-orchestration-figure-1.15.1.diff` (source folder, version,
commits, capture sizes, task card width 476.5 -> 480.5 CSS px).

Files written in the paper worktree `cpue-workflow-paper-worktrees/revise`
(not committed; hashes in `figure-s1/figure-sha256.txt`):
`manuscript/figures/orchestration-source/public-1.15.1/` (new captures),
`supplement/resources/orchestration.{svg,pdf}`, `manuscript/figures/orchestration.{svg,pdf,png}`.

Changes in the views against 1.11.5:
- (a) Same four tasks, roles and Complete states.
- (b) "Output from" shows "Run 16 (round 1)" (Prepare MSE) and "Run 21 (round 1)" (MSE results summary) instead of "Run 001".
- (c) Card heading is still "Container" (link "Container image ↗"); the interface does not use "software image". Code card shows `07d19c614437` (was `af0aac308321`); software line is "R 4.6.0 · Quarto 1.9.37" (was "R 4.6.0 · RTMB 2.0 · Quarto 1.9.37"). Record title: "Job 21 · MSE results summary · Run 21 (round 1)".

## 3b. Figure S1 recaptured at 1.15.2 (supersedes section 3)

Demo main moved to `dafc03185ee2c0499733a7abc1f6c3870986cdbd` (version 1.15.2;
saved records name build commit `69b8fda5a075b0280dd1b8b47de1b51b9a11f0ec`). The
figure was recaptured the same way from `docs/offline.html` of a fresh worktree
at dafc031 (served on 127.0.0.1:8792, View example selected, one paper-API
request blocked; `figure-s1-1.15.2/capture-requests.json`). Capture sizes:
tasks 4352 x 4570, jobs 4352 x 4920, record 4352 x 2448 px.

In the paper worktree (not committed): `public-1.15.1/` removed,
`manuscript/figures/orchestration-source/public-1.15.2/` added, and
`scripts/build-orchestration-figure.R` updated for 1.15.2
(`figure-s1-1.15.2/build-orchestration-figure.diff` against the paper's HEAD:
source folder, version, commits, capture sizes, card width 480.5, panel (c)
title "code and software image", record heading "Software image"). Built with

```sh
cd cpue-workflow-paper-worktrees/revise
R_PROFILE_USER=/dev/null R_LIBS=/home/kyuhank/R/rsvg-lib:/home/kyuhank/R/library \
  Rscript --vanilla scripts/build-figures.R orchestration     # exit 0
cp manuscript/figures/orchestration.{svg,pdf} supplement/resources/
```

A second build gave byte-identical SVG and PNG; the PDF differs only in its
`/CreationDate`. Hashes: `figure-s1-1.15.2/figure-sha256.txt`.

Visible strings, panel (b): header "JOB / REQUIRED INPUTS", "STATE", "OUTPUT FROM";
row "Prepare MSE", "Inputs" "Assessment A1" "Assessment A2" "Assessment B1"
"Assessment B2", "Complete", "Run 16 (round 1)"; row "MSE results summary",
"Inputs" "Constant catch" "Index rule" "Buffered rule", "Complete",
"Run 21 (round 1)". No "Job NN" labels.
Panel (c): title "(c) Part of the run record: code and software image" (set by
the builder); Code card "Code", "07d19c614437", "kyuhank/fisheries-workflow-mse-demo";
second card "Software image", "fisheries-workflow",
"ghcr.io/pacificcommunity/fisheries-workflow", "Software image ↗",
"sha256:9dea950a713b87daad728517138bcb664a151f0f5b44a1d5370623734a5bca9d",
"R 4.6.0 · Quarto 1.9.37".
