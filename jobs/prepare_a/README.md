# Prepare inputs A (`prepare_a`)

Join CPUE index A to annual catches by year and reject an index year without a matching catch.

**Steps:** Index A and annual catches → join by year → assessment inputs A.

**Inputs:** The index `series` in `runs/cpue_a/output.json` and annual `catch` in `runs/extract/output.json`.

**Runs after:** [Extract data (`extract`)](../extract/README.md), [CPUE analysis A (`cpue_a`)](../cpue_a/README.md).

**Settings:** none.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=prepare_a
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/prepare_a/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/prepare_a/output.json` | result values |
| `runs/prepare_a/report.pdf` | report (Quarto PDF) |
| `runs/prepare_a/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/R/render.R) |
| `runs/prepare_a/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Assessment A1 (`assessment_a1`)](../assessment_a1/README.md), [Assessment A2 (`assessment_a2`)](../assessment_a2/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_a/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_a/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_a/record.json)
