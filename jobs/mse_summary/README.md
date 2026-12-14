# MSE results summary (`mse_summary`)

Check that the three rules used the same fitted stocks, scenarios and saved random errors, then compare their catch, biomass and catch stability.

**Steps:** Three rule outputs → compare trial metrics → management comparison.

**Inputs:** The outputs of the constant, index and buffered rules, including the random errors they used.

**Runs after:** [Constant catch (`mse_constant`)](../mse_constant/README.md), [Index rule (`mse_index`)](../mse_index/README.md), [Buffered rule (`mse_buffered`)](../mse_buffered/README.md).

**Settings:** none.

Runs only when MSE is on (`"mse": true`). Each trial runs for 15 years, with 20 paired replicates for each fitted case and growth scenario, and catch is capped at 40% of current biomass.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=mse_summary
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/jobs/mse_summary/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/mse_summary/output.json` | result values |
| `runs/mse_summary/report.pdf` | report (Quarto PDF) |
| `runs/mse_summary/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/R/render.R) |
| `runs/mse_summary/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [MSE report (`mse_report`)](../mse_report/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_summary/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_summary/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_summary/record.json)
