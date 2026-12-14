# Extract data (`extract`)

Run the saved SQL queries on the snapshot to select the CPUE data and annual catches.

**Steps:** SQLite snapshot → recorded SQL → CPUE rows and annual catches.

**Inputs:** `runs/database/snapshot.sqlite`, [`extract.sql`](../../workflow/extract.sql) and [`extract-catch.sql`](../../workflow/extract-catch.sql).

**Runs after:** [Prepare and load (`database`)](../database/README.md).

**Settings:** none.

CPUE rows keep fleet, year, cell, quarter, hooks and albacore catch in numbers. Annual catch is a separate series in tonnes. Released zero counts are kept; missing or suppressed values are not turned into zeros.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=extract
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/extract/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/extract/output.json` | result values |
| `runs/extract/report.pdf` | report (Quarto PDF) |
| `runs/extract/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/extract/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [CPUE analysis A (`cpue_a`)](../cpue_a/README.md), [CPUE analysis B (`cpue_b`)](../cpue_b/README.md), [Prepare inputs A (`prepare_a`)](../prepare_a/README.md), [Prepare inputs B (`prepare_b`)](../prepare_b/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/extract/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/extract/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/extract/record.json)
