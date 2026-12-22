# Checks of version 1.21.0 (23 December 2026)

Version 1.21.0 (release commit 0f1bf0d) changes three things.

- The job reports read differently. CPUE notes give the lowest year, the last
  year's change, iterations and residual degrees of freedom. Assessment notes
  give B/K at the start of the next year, the harvest rate over r/2, the
  log-index sum of squares, catch against MSY and a runs test of the residuals.
  MSE tables are split by growth scenario and give AAV and trial counts. Data
  notes name the extracted strata and the number of strata fished per year.
  Reports format saved values only.
- The effort creep that CPUE analysis B assumes is now the workflow setting
  `effort_creep_b` (0, 0.005, 0.01 or 0.02 a year; default 0.01, the value
  that was fixed in code before).
- `scale/` holds a scale test: the workflow at all 144 combinations of the
  supplied settings.

The analysis repositories are pinned at cpue f53975a, assessment ab61f8e and
mse 5236021. Run records name coordinator commit 3ab1825.

## Same results as 1.20.0

A fresh 22-job run in Docker gave `output.json` files byte-identical to the
1.20.0 saved example for every job (`output-sha256.txt`: "same" for all 22).

## Reproduction from the archive

`make reproduce` from `fisheries-workflow-offline-1.21.0.zip` (sha256
22ae550a3865ad7802c74871eab228f2358cfe356301c2dd76ec535e884dd6dc): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; all 22 rerun `output.json` files were byte-identical to the saved
ones; the archive checksum was unchanged afterwards. Jobs ran in Docker with no
network and no image pulls. Log: `reproduce.txt`.

The same archive was reproduced on two HTCondor batch clusters with
`PAPER_RUNTIME=process`, inside the published image
(`ghcr.io/pacificcommunity/fisheries-workflow@sha256:9dea950a…`), one job per
cluster: exit 0 and "22 numerical outputs agree" at both, in 72 s and 120 s.
In this mode the records say the image was declared by the job, not verified.

## Effort creep set to zero (`creep0/`)

The 1.19.0 check of this case had to patch the CPUE code, so all 22 jobs
reran. Now the case is one setting. Starting from the saved example, with
`{"effort_creep_b": 0}` and the run started from the last job
(`--start mse_report`), the planner found one changed job (`cpue_b`), reran 14
jobs and kept 8: submission, qc, database, extract, cpue_a, prepare_a,
assessment_a1 and assessment_a2. The kept outputs were unchanged. All 22
outputs equal those of a full rerun at the same setting and those of the
1.19.0 patched case. B/K in 2021 is 0.484 (B1) and 0.479 (B2); under constant
catch with baseline growth, 5 of 20 trials fall below B/K = 0.2 for B1 and
for B2 (`creep0/summary.json`, from `creep0/summarise.py`).

## Scale test (`scale/`)

`scale/grid.py` in the coordinator writes the 144 combinations of the supplied
settings (data snapshot 2021 or 2022; CPUE A filter off or on; four effort
creep rates for CPUE B; three growth rates for the second assessments; three
MSE catch buffers). Each grid point is a separate 22-job workflow. At each
point the workflow ran in full, then one setting was changed (rotating through
the five) and the run was started again from the last job, so the planner
decided what to rerun. Points ran in process mode, one worker per workflow,
in 18 batch jobs of two lanes split between two HTCondor clusters
(coordinator commit de16b6e; results checked with `scale/check-grid.py` at
a4a7548, which differs only in how it reports failed points).

| Measure | Result |
| --- | --- |
| Workflows; job runs | 144; 3,168 full and 1,824 after a change |
| Distinct computations | 784 (distinct output checksums over all jobs) |
| Wall time of the grid | 27.7 min (36 lanes) |
| Reruns after a change, expected = planned = observed at every point | last_year 22, min_hooks_a 14, effort_creep_b 14, growth_rate_2 10, mse_buffer 3 |
| Kept jobs after a change | unchanged at every point |
| Outputs after a change against a fresh run of the neighbouring point | equal, all 22 jobs at all 144 points |
| Outputs per job against combinations of upstream settings | equal for all 22 jobs; one output per combination, across both clusters |
| Record check on all 288 folders | "all run records agree" |
| One-byte tamper (one output per point, 121 different files) | named at all 144 points; clean after restoring |
| Full workflow, median (range) | 149 s (100 to 284) |
| Job processes per job, median (range) | 4.6 s (2.8 to 14.8), mostly report rendering |
| Coordinator time per job, median (range) | 2.1 s (1.3 to 4.1) |

Expectations come from the grid, `workflow/jobs.json` and a table of which job
records which setting, not from the coordinator's plan. The record check is
the standalone script `scale/check_records.py`; `scale/check-grid.py` also
requires 22 records per folder, the same records as `state.json`, and the grid
point's settings in the workflow and in each job record. Coordinator time per
job is the workflow's wall time minus the times in the jobs' process receipts,
divided by 22. It is an upper bound: it also holds the coordinator's start,
image and software probes, and the first submission run before the QC return.
The 144 points are separate workflows, so the planner and state file stay at
22 jobs each; the test does not show one graph of thousands of jobs.

## Other checks

`make check` (on a batch cluster, inside the published image),
`scripts/check-reports.py`, `scripts/check-mse.py`, `scripts/check-diagram.py`
and `scripts/check-strata.py` passed. `make test` passed in each analysis
repository.

The live service needs no update for this version: live runs check out `main`
of this repository when they start, the hosted function is unchanged, and a
request without `effort_creep_b` uses the default.

The 1.20.0 archive and its check record (`../checks-1.20.0-20261223/`) stay in
place.

## Evidence files

- `output-sha256.txt`: SHA-256 of each job's `output.json` in the 1.21.0 saved
  example, and whether it equals 1.20.0.
- `reproduce.txt`: the log of `make reproduce` from the 1.21.0 archive.
- `htcondor/`: the batch job script and, for each of the two clusters, the job
  information and the last lines of `make reproduce` in process mode.
- `creep0/`: the setting, the plan, the 22 outputs and their summary.
- `scale/grid-check.json`: the output of `scale/check-grid.py`.
- `scale/results.tar.gz`: per point, the settings, plan, run summaries
  (checksums, recorded settings, process times), record checks, tamper test
  and times.
