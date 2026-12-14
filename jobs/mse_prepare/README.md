# Prepare MSE (`mse_prepare`)

Project each fitted Schaefer stock one year past the last assessment catch, then draw one set of seeded growth and observation errors for all three harvest rules to share.

**Steps:** Four fitted cases → define future trials → shared simulation inputs.

**Inputs:** All four assessment outputs: r, K, q, annual catches, observed indices and the declared next-year biomass.

**Runs after:** [Assessment A1 (`assessment_a1`)](../assessment_a1/README.md), [Assessment A2 (`assessment_a2`)](../assessment_a2/README.md), [Assessment B1 (`assessment_b1`)](../assessment_b1/README.md), [Assessment B2 (`assessment_b2`)](../assessment_b2/README.md).

**Settings:** none.

Runs only when MSE is on (`"mse": true`). Each trial runs for 15 years, with 20 paired replicates for each fitted case and growth scenario, and catch is capped at 40% of current biomass.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=mse_prepare
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/jobs/mse_prepare/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/mse_prepare/output.json` | result values |
| `runs/mse_prepare/report.pdf` | report (Quarto PDF) |
| `runs/mse_prepare/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-mse-demo/blob/c674419e91519bf6051341643cd710d35eb57ffe/R/render.R) |
| `runs/mse_prepare/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Constant catch (`mse_constant`)](../mse_constant/README.md), [Index rule (`mse_index`)](../mse_index/README.md), [Buffered rule (`mse_buffered`)](../mse_buffered/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_prepare/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_prepare/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/mse_prepare/record.json)
