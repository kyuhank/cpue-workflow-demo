# Scripts

Most scripts are called through the Makefile (`make help`). The rest are checks
or one-step tools run by hand. Python checks need Playwright with Chromium.

## Make targets

| Script | Target | Does |
| --- | --- | --- |
| `run-workflow.R` | `run`, `job`, `plan`, `bundle`, `compare`, `hydrate-sources` | runs the jobs; the calculations run through each analysis repository's Makefile |
| `setup-host.R` | `setup`, `setup-local` | installs the host R packages |
| `build-site.R` | `site` | builds the result pages from finished runs |
| `release.R` | `release` | packs the saved sources and results; runs no analysis |
| `offline.R`, `offline.sh` | `reproduce` | checks the saved sources and images, then reruns the saved jobs |
| `prepare-offline.R` | `portable` | collects a release, its images and the R package sources |
| `run-live.R`, `check-live.R` | `live` | runs and checks the hosted workflow |
| `local.sh`, `run-local.R` | `local` | serves the page with local Docker images |

## Checks

| Script | Checks |
| --- | --- |
| `check-reports.py` | every saved PDF report, through the result browser |
| `check-mse.py` | MSE reports, their input records and the Live rerun scope |
| `check-diagram.py` | the workflow diagram layout and output controls |
| `check-strata.py` | that the six strata in the extract query follow the 500,000-hook rule |
| `check-records.py` | input tracing in the saved records (`--online` also reruns a job) |
| `check-replay.py` | that "Replay run" follows the saved event order offline |
| `check-browser.py` | the saved view and the Live controls against HTTP fixtures |
| `check-settings.py` | settings, reuse and highlighting at a mocked Live service |
| `check-connection.py` | recovery when the live service drops, and the saved fallback |
| `check-orchestration.py` | the orchestration views against a mocked Live service |
| `check-download.py` | the download of a full run bundle |
| `check-handover.py` | handover between jobs in the browser |
| `check-service.py` | that the hosted service answers |
| `pdf_checks.py` | helpers shared by the browser checks |

## Data and site upkeep

| Script | Does |
| --- | --- |
| `import-public-data.py` | builds the albacore example from the two WCPFC archives in `data/public/` |
| `generate-data.R`, `import-r-data.py` | make and store the synthetic example data |
| `seed-public-data.py` | writes the PostgreSQL seed for the hosted service |
| `refresh-interface.py` | updates page wording without touching saved results |
| `pin-guide-links.py` | points the job guides' code links at the pinned commits |
| `preserve-runtime.sh` | saves every image a run used |
| `announce.sh`, `setup-runner-r.sh` | set up a GitHub Actions runner |
