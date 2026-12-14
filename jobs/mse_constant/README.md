# Constant catch (`mse_constant`)

Test a constant catch equal to the recent mean catch, in the shared seeded trials.

**Steps:** Shared trials → fixed annual catch → catch and biomass outcomes.

**Inputs:** Stocks, scenarios and saved `error_streams` in `runs/mse_prepare/output.json`.

**Runs after:** [Prepare MSE (`mse_prepare`)](../mse_prepare/README.md).

**Settings:** none.

Runs only when MSE is on (`"mse": true`). Each trial runs for 15 years, with 20 paired replicates for each fitted case and growth scenario, and catch is capped at 40% of current biomass.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=mse_constant
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/jobs/mse_constant/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/mse_constant/output.json` | result values |
| `runs/mse_constant/report.pdf` | report (Quarto PDF) |
| `runs/mse_constant/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/R/render.R) |
| `runs/mse_constant/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [MSE results summary (`mse_summary`)](../mse_summary/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_constant/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_constant/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_constant/record.json)
