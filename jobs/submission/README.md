# Data submission (`submission`)

Select the requested years from the supplied public catch and effort records.

**Path:** Source records → select final year → submitted rows.

**Inputs:** [`data/public-source.json`](../../data/public-source.json), including aggregate fishing rows and the separate annual catch series.

**From:** None.

**Settings:** `last_year` (default: 2021).

The public input preserves released values. To show the return step, the provider's copy sets the hooks of its first record to zero; quality checking returns that record and the released rows are resubmitted (see [`qc`](../qc/README.md)).

From the repository root, run this job and prepare any required inputs:

```sh
make job JOB=submission
```

[run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/submission/run.R) is the entry point. It receives the coordinator’s named
`context` and uses the recorded shared libraries; a copied script is not standalone.
See the [job guide](../README.md) for container and output options.

| Saved file | Contents |
| --- | --- |
| `runs/submission/output.json` | saved calculation result |
| `runs/submission/report.pdf` | compiled Quarto result PDF |
| `runs/submission/report.html` | result page from [component renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/submission/record.json` | producing inputs, settings, exact code and software |

**Used by:** [Quality check (`qc`)](../qc/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/submission/record.json)
