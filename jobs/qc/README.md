# Quality check (`qc`)

Check that effort is positive, catch is not negative and each source row ID is unique.

**Steps:** Submitted rows → check effort, catch and IDs → accepted rows.

**Inputs:** `runs/submission/output.json`; supplied raw-source rows are available for correction.

**Runs after:** [Data submission (`submission`)](../submission/README.md).

**Settings:** none.

To show the return step, the provider's copy has zero hooks in its first record. QC rejects that record, the submission goes back to the data provider, and the corrected rows are resubmitted before the database is loaded. The corrected rows replace the submitted result and its record, so later results are the same as if there had been no error.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=qc
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/qc/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/qc/output.json` | result values |
| `runs/qc/report.pdf` | report (Quarto PDF) |
| `runs/qc/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/qc/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Prepare and load (`database`)](../database/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/record.json)
