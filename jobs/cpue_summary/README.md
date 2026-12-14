# Compare CPUE results (`cpue_summary`)

Compare the two saved CPUE indices without fitting another model.

**Steps:** Indices A and B → align years → index comparison.

**Inputs:** The `series` and method metadata in `runs/cpue_a/output.json` and `runs/cpue_b/output.json`.

**Runs after:** [CPUE analysis A (`cpue_a`)](../cpue_a/README.md), [CPUE analysis B (`cpue_b`)](../cpue_b/README.md).

**Settings:** none.

The result keeps each index's method, prediction strata, weights, units and checks. A adjusts for cell and quarter; B for quarter only.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=cpue_summary
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/cpue_summary/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/cpue_summary/output.json` | result values |
| `runs/cpue_summary/report.pdf` | report (Quarto PDF) |
| `runs/cpue_summary/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/cpue_summary/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [CPUE report (`cpue_report`)](../cpue_report/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_summary/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_summary/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_summary/record.json)
