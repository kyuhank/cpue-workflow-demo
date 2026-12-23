# Traceable CPUE Workflow

[Open the demo](https://kyuhank.github.io/cpue-workflow-demo/) · [Offline copy, version 1.21.0](https://kyuhank.github.io/cpue-workflow-demo/downloads/fisheries-workflow-offline-1.21.0.zip)

This demo follows public longline catch and effort data through CPUE
standardisation, stock assessment and management strategy evaluation (MSE). It
shows how each result can be traced back to the data, code and software that
produced it.

The example has 22 jobs, from data submission to the MSE report. Each job runs
from a fixed commit inside a fixed software image, and writes a run record
(`record.json`) naming the commit, the image and the checksum of every input.
When one input, setting or image changes, only the jobs that depend on it are
rerun; the others keep their results and records.

The models are deliberately simple. They show the workflow and give no stock
advice.

## Run it

You need R (with `jsonlite`, `digest`, `DBI` and `RSQLite`), Make, Docker, Git
and a POSIX shell.

```sh
make run                # run all jobs; results go to runs/
make job JOB=cpue_a     # run one job and the jobs it needs
make check              # check sources and interfaces
```

From an extracted offline copy, get the software image once while online (or
load a saved copy, see [OFFLINE.md](OFFLINE.md)), then rerun the saved jobs:

```sh
docker pull ghcr.io/pacificcommunity/fisheries-workflow@sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30
make reproduce          # rerun the saved jobs and compare the outputs
```

## What is where

| To see | Go to |
| --- | --- |
| Jobs and how they connect | [job guides](jobs/README.md), [job list](workflow/jobs.json) |
| The R analyses | [CPUE](https://github.com/kyuhank/cpue-workflow-cpue), [assessment](https://github.com/kyuhank/cpue-workflow-assessment), [MSE](https://github.com/kyuhank/cpue-workflow-mse) |
| Saved results and run records | [result browser](https://kyuhank.github.io/cpue-workflow-demo/example/); locally `runs/<job>/output.json` and `record.json` |
| Reports | [CPUE](https://kyuhank.github.io/cpue-workflow-demo/example/cpue_report/report.pdf), [assessment](https://kyuhank.github.io/cpue-workflow-demo/example/assessment_report/report.pdf), [MSE](https://kyuhank.github.io/cpue-workflow-demo/example/mse_report/report.pdf) |
| Using it for another workflow | [ADAPT.md](ADAPT.md) |
| Keeping or sharing a run offline | [OFFLINE.md](OFFLINE.md) |

The coordinator in this repository runs the jobs in order. The three analysis
repositories each hold their own R code and Makefile.

## Folders

| Folder | Holds |
| --- | --- |
| `R/` | the coordinator: job order, sources, inputs, images, local and hosted runs |
| `workflow/` | the job list and the SQL that extracts the CPUE records |
| `scripts/` | Make target scripts and checks (see [scripts/README.md](scripts/README.md)) |
| `data/` | the public data, their notices and the synthetic example |
| `jobs/` | one guide per job |
| `app/` | the web page |
| `cloud/`, `supabase/` | the hosted service |
| `docs/` | the published site, the saved example and check records |
| `tests-r/`, `tests/` | coordinator tests (`make check`) and data import tests |
| `examples/` | an adaptation to another study (MQMF) |

## What a run shows

A full run includes a data check. To show the return step, the workflow sets
the hooks of one submitted record to zero; the released data have no such
record. Quality checking returns it to the data provider, the provider
resubmits the released values, the check passes and the database loads. The
record lies outside the six strata used for CPUE, so the results do not change.

The data jobs (submission, quality check, database and extract) open a
read-only view of the saved database in the browser. It uses the bundled sql.js
library and needs no network.

## The web page

The page runs jobs live through GitHub Actions. If the live service does not
answer within 5 seconds, the page opens the saved example instead and says so.
"Replay run" steps through the saved run's event log in about a minute; nothing
is recalculated, and each result shown is the saved file with its checksum.

`health.yml` sends a read-only request to the service each week so that the free
hosted project does not pause. `online.yml` runs the hosted workflow on request.
`docs/live-status.json` holds the date of the last manual check, shown on the
page as "Live run last checked".

To keep a run, download it from the page: the download holds its sources,
inputs, software versions, outputs and records. Keep the image archives as
well. To collect a release, its images and the R package sources it needs in
one folder:

```sh
make portable ARCHIVE=release.zip OUTPUT=portable-workflow PACKAGE_SOURCES=/path/to/R-sources
```

See [OFFLINE.md](OFFLINE.md#prepare-an-offline-share) for details.

## Data

The data are released WCPFC/SPC aggregates for the Fiji longline fleet by
quarter and 5° cell, 2000–2022. Rows are not individual sets, and vessels are
not identified. Hooks are `HHOOKS × 100` and catch is albacore in numbers
(`ALB_N`). Annual South Pacific albacore catch, in tonnes, is a separate series.
Masked cells are left out; their zeros are not observed zero catches. CPUE uses
six fixed cell–quarter strata, so the index is not a validated measure of
stock-wide abundance.

Please keep the [data notices](data/public/README.md) and
[software licences](THIRD_PARTY.md) with any copy.
