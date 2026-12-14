# MSE report (`mse_report`)

Write the saved MSE comparison up as a Quarto report. Proportions of trials describe this illustration only; they are not validated estimates of risk.

**Steps:** Saved management comparison → describe trade-offs and limits → MSE report.

**Inputs:** `runs/mse_summary/output.json` and the report job's saved run record.

**Runs after:** [MSE results summary (`mse_summary`)](../mse_summary/README.md).

**Settings:** none.

Runs only when MSE is on (`"mse": true`). Each trial runs for 15 years, with 20 paired replicates for each fitted case and growth scenario, and catch is capped at 40% of current biomass.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=mse_report
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/jobs/mse_report/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/mse_report/output.json` | result values |
| `runs/mse_report/report.pdf` | report (Quarto PDF) |
| `runs/mse_report/report.html` | result page, made from [report.qmd](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/jobs/mse_report/report.qmd) |
| `runs/mse_report/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** no other job.

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_report/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_report/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_report/record.json)
