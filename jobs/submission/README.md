# Data submission (`submission`)

Select the requested years from the supplied public catch and effort records.

**Steps:** Source records → select final year → submitted rows.

**Inputs:** [`data/public-source.json`](../../data/public-source.json), including aggregate fishing rows and the separate annual catch series.

**Runs after:** nothing; this is the first job.

**Settings:** `last_year` (default: 2021).

The public input keeps the released values. To show the return step, the provider's copy sets the hooks of its first record to zero; quality checking returns that record and the released rows are resubmitted (see [`qc`](../qc/README.md)).

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=submission
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/submission/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/submission/output.json` | result values |
| `runs/submission/report.pdf` | report (Quarto PDF) |
| `runs/submission/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/submission/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Quality check (`qc`)](../qc/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/record.json)
