# CPUE analysis A (`cpue_a`)

Estimate annual CPUE with a quasipoisson GLM adjusting for year and cell–quarter stratum.

**Steps:** Catch and effort rows → adjusted GLM → annual CPUE index A.

**Inputs:** The aggregate `sets` rows in `runs/extract/output.json`.

**Runs after:** [Extract data (`extract`)](../extract/README.md).

**Settings:** `min_hooks_a`, recorded as `min_hooks` (default: 0).

The model uses a log(hooks / 1000) offset. Each stratum with data is predicted at 1,000 hooks, the predictions are averaged on the response scale with equal weights, and the index is divided by its first-year value. With the effort filter on (`min_hooks_a` = 1,000,000), cells (year, area and quarter) with fewer than 1 million hooks are dropped before the fit: 5 of the 132 public cells up to 2021. Every year and stratum keeps at least one cell. The synthetic test data keep the earlier Poisson example with vessel effects.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=cpue_a
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/jobs/cpue_a/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/cpue_a/output.json` | annual indices, absolute CPUE, prediction support and model checks |
| `runs/cpue_a/report.pdf` | report (Quarto PDF) |
| `runs/cpue_a/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/491444079d404f1829896b5b73dd239031f0d539/R/render.R) |
| `runs/cpue_a/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Compare CPUE results (`cpue_summary`)](../cpue_summary/README.md), [Prepare inputs A (`prepare_a`)](../prepare_a/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_a/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_a/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_a/record.json)
