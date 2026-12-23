# Checks of version 1.22.0 (23 December 2026)

Version 1.22.0 (release commit 5ebdb43) moves every job to a new version of
the software image, with current versions of R, RTMB, TMB and Quarto:

| Software | 1.21.0 (image v1.1) | 1.22.0 (image v1.3) |
| --- | --- | --- |
| R | 4.6.0 | 4.6.2 |
| RTMB | 2.0 | 3.0 |
| TMB | 1.9.25 | 1.9.27 |
| RcppEigen | 0.3.4.0.2 | 0.5.0.1-1 |
| Matrix | 1.7-5 (from R) | 1.7-8 |
| jsonlite | 2.0.0 | 2.1.0 |
| Quarto (Typst) | 1.9.37 (0.14.2) | 1.11.10 (0.15.1) |

The image is
`ghcr.io/pacificcommunity/fisheries-workflow@sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30`.
The analysis repositories are pinned at cpue 15c995b, assessment 5dd070c and
mse b3c67c5; each changes only the image in `runtime.json`. The coordinator
ran with jsonlite 2.1.0, digest 0.6.39, DBI 1.4.0 and RSQLite 3.54.1 on R
4.6.2. Run records name coordinator commit 108ccd9.

`make check` now also checks that each job guide links to the pinned commit of
its analysis repository (`scripts/pin-guide-links.py --check`).

## Same results as 1.21.0

A fresh 22-job run in Docker gave `output.json` files byte-identical to the
1.21.0 saved example for every job (`output-sha256.txt`: "same" for all 22).
No value moved, so no tolerance was needed. Quarto 1.11 writes a list of font
names (`.quarto/typst/available-fonts.json`) into each report folder and no
longer copies Typst packages there.

## Reproduction from the archive

`make reproduce` from `fisheries-workflow-offline-1.22.0.zip` (sha256
b08cda6607fd80bd16dd96fc0f1707288de7c550fdb836195d73f2f383d139a8): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; all 22 rerun `output.json` files were byte-identical to the saved
ones; the archive checksum was unchanged afterwards. Jobs ran in Docker with no
network and no image pulls. Log: `reproduce.txt`.

The same archive was reproduced on two HTCondor batch clusters with
`PAPER_RUNTIME=process`, inside the published image, one job per cluster:
exit 0 and "22 numerical outputs agree" at both, in 152 s and 142 s.
In this mode the records say the image was declared by the job, not verified.

## Effort creep set to zero (`creep0/`)

Starting from the saved example, with `{"effort_creep_b": 0}` and the run
started from the last job (`--start mse_report`), the planner found one changed
job (`cpue_b`), reran 14 jobs and kept 8. All 22 outputs are byte-identical to
those of the 1.21.0 check. B/K in 2021 is 0.484 (B1) and 0.479 (B2); under
constant catch with baseline growth, 5 of 20 trials fall below B/K = 0.2 for
B1 and for B2 (`creep0/summary.json`).

## Scale test (`scale/`)

The 144 combinations of the supplied settings, as for 1.21.0: each point a
separate 22-job workflow, run in full, then rerun from the last job after one
setting was changed. Points ran in process mode, one worker per workflow, in
18 batch jobs of two lanes split between two HTCondor clusters (coordinator
commit fd908d6, whose workflow code is that of the release; the release adds
the guide links and their check, NEWS, and the rebuilt example, site and
archive. Results checked with `scale/check-grid.py` at 5ebdb43).

| Measure | Result |
| --- | --- |
| Workflows; job runs | 144; 3,168 full and 1,824 after a change |
| Distinct computations | 784 (distinct output checksums over all jobs) |
| Wall time of the grid | 52.6 min (36 lanes in 18 batch jobs) |
| Reruns after a change, expected = planned = observed at every point | last_year 22, min_hooks_a 14, effort_creep_b 14, growth_rate_2 10, mse_buffer 3 |
| Kept jobs after a change | unchanged at every point |
| Outputs after a change against a fresh run of the neighbouring point | equal, all 22 jobs at all 144 points |
| Outputs per job against combinations of upstream settings | equal for all 22 jobs; one output per combination, across both clusters |
| Record check on all 288 folders | "all run records agree" |
| One-byte tamper (one output per point, 121 different files) | named at all 144 points; clean after restoring |
| Full workflow, median (range) | 187 s (109 to 406) |
| Job processes per job, median (range) | 5.7 s (2.9 to 15.8), mostly report rendering |
| Coordinator time per job, median (range) | 2.7 s (1.4 to 6.2) |

The times are longer than for 1.21.0 (149 s, 4.6 s and 2.1 s), mostly in
report rendering: with Quarto 1.11.10 it took a median 3.8 s per job on one
cluster and 6.9 s on the other, against 3.2 s and 4.8 s on the same clusters
with Quarto 1.9.37 (`scale/job-times.py` on each version's
`results.tar.gz`; per-job times in `scale/job-times.json`). The
coordinator time per job is the workflow's wall time minus the times in the
jobs' process receipts, divided by 22: an upper bound, as for 1.21.0.

## Other checks

`make check` (on a batch cluster, inside the published image),
`scripts/check-reports.py`, `scripts/check-mse.py`, `scripts/check-diagram.py`
and `scripts/check-strata.py` passed. `make test` passed in each analysis
repository.

The live service needs no update for this version: live runs check out `main`
of this repository when they start, take the image from the analysis
repositories' pinned `runtime.json`, and the hosted function is unchanged.

The 1.21.0 archive and its check record (`../checks-1.21.0-20261223/`) stay in
place.

## Evidence files

- `output-sha256.txt`: SHA-256 of each job's `output.json` in the 1.22.0 saved
  example, and whether it equals 1.21.0.
- `reproduce.txt`: the log of `make reproduce` from the 1.22.0 archive.
- `htcondor/`: the batch job script and, for each of the two clusters, the job
  information and the last lines of `make reproduce` in process mode.
- `creep0/`: the setting, the plan, the 22 outputs and their summary.
- `scale/grid-check.json`: the output of `scale/check-grid.py`.
- `scale/job-times.py`, `scale/job-times.json`: per-job process times of the
  full runs, overall and by group of batch jobs (one group per cluster).
- `scale/results.tar.gz`: per point, the settings, plan, run summaries
  (checksums, recorded settings, process times), record checks, tamper test
  and times.
