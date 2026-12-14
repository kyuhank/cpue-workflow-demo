# CPUE report (`cpue_report`)

Write the saved CPUE comparison up as a Quarto report. It reads the saved result and run record and does not refit the models.

**Steps:** Saved index comparison → describe methods and values → CPUE report.

**Inputs:** `runs/cpue_summary/output.json` and the report job's saved run record.

**Runs after:** [Compare CPUE results (`cpue_summary`)](../cpue_summary/README.md).

**Settings:** none.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=cpue_report
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/cpue_report/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/cpue_report/output.json` | result values |
| `runs/cpue_report/report.pdf` | report (Quarto PDF) |
| `runs/cpue_report/report.html` | result page, made from [report.qmd](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/cpue_report/report.qmd) |
| `runs/cpue_report/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** no other job.

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_report/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_report/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_report/record.json)
