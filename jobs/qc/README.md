# Quality check (`qc`)

Check positive effort, non-negative released catch and unique source-row IDs.

**Path:** Submitted rows → check effort, catch and IDs → accepted rows.

**Inputs:** `runs/submission/output.json`; supplied raw-source rows are available for correction.

**From:** [Data submission (`submission`)](../submission/README.md).

**Settings:** No job-specific settings (`{}`).

To show the return step, the provider's copy has zero hooks in its first record. QC rejects that record, the submission goes back to the data provider, and the corrected rows are resubmitted before the database is loaded. The correction replaces the submitted result and its record; later results are the same as without the error.

From the repository root, run this job and prepare any required inputs:

```sh
make job JOB=qc
```

[run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/a4fe358e1ca4400556ca7ca9ec14af098e9ea61d/jobs/qc/run.R) is the entry point. It receives the coordinator’s named
`context` and uses the recorded shared libraries; a copied script is not standalone.
See the [job guide](../README.md) for container and output options.

| Saved file | Contents |
| --- | --- |
| `runs/qc/output.json` | saved calculation result |
| `runs/qc/report.pdf` | compiled Quarto result PDF |
| `runs/qc/report.html` | result page from [component renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/a4fe358e1ca4400556ca7ca9ec14af098e9ea61d/R/render.R) |
| `runs/qc/record.json` | producing inputs, settings, exact code and software |

**Used by:** [Prepare and load (`database`)](../database/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/qc/record.json)
