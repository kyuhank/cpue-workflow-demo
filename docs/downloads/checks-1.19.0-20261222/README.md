# Checks of version 1.19.0 (22 December 2026)

Version 1.19.0 (release commit a35ef48; site and records at c6b55eb) revises
the report text, names each job from `workflow/jobs.json`, adds the
batch-cluster run mode (`PAPER_RUNTIME=process`) and moves earlier archives to
the GitHub release `archives-1.10-1.18`. The analysis repositories are cpue
54dc372, assessment 82b206d and mse 7ac83a3. Run records name coordinator
commit f25ba87. A fresh 22-job run gave `output.json` files byte-identical to
version 1.18.0 for every job.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.19.0.zip` (sha256
0a7af6b1d8fd2b478e92b705b8bdfb613ed3d32e64632998fc7d5d2971878159): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; the archive checksum was unchanged afterwards. Jobs ran in Docker
with `--network none --pull never`. Log: `reproduce.txt`.

The same archive was reproduced on two HTCondor batch clusters with
`PAPER_RUNTIME=process`, inside the published image
(`ghcr.io/pacificcommunity/fisheries-workflow@sha256:9dea950a…`), one job per
cluster: exit 0 and "22 numerical outputs agree" at both, in 70 s and 118 s.
In this mode the records say the image was declared by the job, not verified.

## Live runs

`scripts/check-live.R --mode execute` against commit c6b55eb, one reader for
the first four cases and a fresh reader for the job-scope case. Each check
compares the downloaded records, outputs, sources and PDF checksums with the
published result and with the jobs it expected to rerun or keep.

| Case | Change | Jobs rerun | Jobs kept | Manual handovers | GitHub Actions run |
| --- | --- | --- | --- | --- | --- |
| baseline | none (fresh reader) | 22 | 0 | none | 50934457617 |
| growthupdate | `growth_rate_2` 0.35 to 0.30 | 10 | 12 | assessment | 50937065605 |
| msebuffer | `mse_buffer` 0.8 to 0.6 | 3 | 19 | none | 50937964135 |
| cpue-update | `min_hooks_a` 0 to 1,000,000 | 14 | 8 | cpue, assessment | 50938594990 |
| jobscope | rerun CPUE A only (fresh reader) | 5 | 0 | none | 50939616594 |

The first attempts at growthupdate and jobscope stopped when one status request
to the hosted service failed (HTTP 503 and HTTP 400); msebuffer and cpue-update
then found the first reader still busy. The hosted runs themselves finished.
The growth update that completed in the first attempt set the rate to 0.35, so
the passing growthupdate set it back to 0.30. All five cases passed on the
second attempt.

## Live and local results

`scripts/offline.R compare --output <live baseline>/reference`, run in the
unzipped archive, compares the GitHub Actions baseline with the saved example
made on another computer: "22 numerical outputs agree (relative 1e-8; absolute
1e-9; recorded diagnostic exceptions)" (`compare-live.txt`). Four outputs are
byte-identical; the others differ only within these tolerances.

## CPUE A effort filter, local run

Same steps as for version 1.16.0 (baseline, then `min_hooks_a` 1,000,000 with
`--start cpue_a` in the same output folder): 14 jobs reran and 8 kept their run
records; cpue_a used 127 records and excluded 5. `filter/results.json` equals
the 1.18.0 result in every field. `filter/state-filter.json` is the workflow
state after the filter run.

## Data to 2022 and effort creep, local runs

Both runs start from the baseline settings (data to 2021). Numbers are in
`updates.json`, written by `updates.py` from the `output.json` files.

Data to 2022 (`last_year` 2022): all 22 jobs reran. Final B/K rises from 0.501
to 0.581 (A1), 0.495 to 0.576 (A2), 0.398 to 0.476 (B1) and 0.394 to 0.473
(B2). Over all 160 trials, median final B/K becomes 0.172 (constant catch),
0.525 (index rule) and 0.628 (buffered rule), against 0.074, 0.359 and 0.487.

CPUE B without effort creep (0.01 a year to 0): a check commit of the CPUE
repository changes only this value; a check commit of the coordinator pins it,
so every record names a new coordinator commit and all 22 jobs reran. The 8
outputs that do not depend on CPUE B were byte-identical to the baseline. Final
B/K in 2021 becomes 0.484 (B1) and 0.479 (B2), against 0.398 and 0.394 with
creep; A1 and A2 stay at 0.501 and 0.495. The gap between the A and B cases
falls from about 0.10 to about 0.02. Over all 160 trials, median final B/K
becomes 0.155, 0.424 and 0.528 for the three rules, and the share of trials
below B/K = 0.2 under constant catch falls from 76.9% to 57.5%.

The case was run again from patch files on 22 December 2026, with the same
results; the patches, the script, every job's `output.json` and a summary are
in `creep0/` (see its README).

## Supplement Figure S1

Recaptured from the 1.19.0 saved example, served locally, with
`../checks-1.15.1-20261214/scripts/capture-figure-s1.py`. The job names and
record labels changed in this version.

## Other checks

`make check`, `scripts/check-reports.py`, `scripts/check-mse.py` and
`scripts/check-diagram.py` passed. The report checks now look for the key facts
of each report rather than exact sentences.

## Strata rule

`python3 -I scripts/check-strata.py`: "PASS: the 6 strata in the extract query
follow the rule (at least 500,000 hooks in every year from 2000) for data to
2021, 2022." The check applies the rule to the public source and compares the
result with the list in `workflow/extract-public.sql`.

## Evidence files

- `live/`: for each live case, the request (`*-case.json`) and the check's
  summary (`*-report.json`), with the GitHub Actions run number.
- `htcondor/`: the batch job script and, for each of the two sites, the job
  information and the last line of `make reproduce` from the 1.19.0 archive in
  process mode. Machine names are removed.
- `creep0/`: the check case without effort creep.
