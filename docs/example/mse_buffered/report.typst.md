---
lang: en-NZ
keep-md: true
format:
  html:
    minimal: true
    embed-resources: true
    fig-format: svg
    toc: false
    theme: none
  typst:
    papersize: a4
    margin:
      x: 16mm
      y: 15mm
    fontsize: 9.5pt
    mainfont: DejaVu Sans
    fig-format: svg
    keep-typ: true
    toc: false
    include-in-header:
      text: |
        #set text(fill: rgb("#243649"), hyphenate: false)
        #set par(leading: 0.62em, justify: false)
        #show link: set text(fill: rgb("#17688a"))
knitr:
  opts_chunk:
    dev.args:
      bg: transparent
execute:
  echo: false
  warning: false
  message: false
  fig-width: 8
  fig-height: 2.7
---

<style>
body { max-width: 860px; margin: 24px auto; padding: 0 22px; font: 15px/1.5 system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; color: #243649; background: #fff; }
.demo-strip { margin: 0 0 10px; font-size: 12px; color: #7a8794; text-align: right; }
.report-head { margin: 0 0 16px; }
.report-head .kind { margin: 0; font-size: 12px; font-weight: 700; }
.report-head h1 { font-size: 23px; font-weight: 650; line-height: 1.25; margin: 2px 0 0; }
.report-head .meta { font-size: 13px; color: #5d6b78; margin: 3px 0 0; }
.kind-data { border-bottom: 2px solid #2f6b4f; padding-bottom: 7px; }
.kind-data .kind, .kind-data ~ h2 { color: #2f6b4f; }
.kind-analysis { border-left: 4px solid #17688a; padding: 3px 0 3px 12px; }
.kind-analysis .kind, .kind-analysis ~ h2 { color: #17688a; }
.kind-summary { background: #f3f0f7; border-radius: 4px; padding: 10px 14px; }
.kind-summary .kind, .kind-summary ~ h2 { color: #6b4f8a; }
.kind-report .kind, .kind-report ~ h2 { color: #1f3a5f; }
.kind-report h1 { font-size: 25px; }
.kind-report .subtitle { margin: 4px 0 10px; color: #5d6b78; }
.report-meta { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 6px 18px; margin: 0; padding: 7px 0; border-top: 2px solid #1f3a5f; border-bottom: 1px solid #1f3a5f; text-align: left; }
.report-meta dt { font-size: 11px; color: #5d6b78; }
.report-meta dd { margin: 0; font-size: 13px; }
.caption { margin: 2px 0 12px; font-size: 13px; color: #4d5b68; }
h2 { font-size: 16px; font-weight: 700; margin: 18px 0 6px; }
p { margin: 8px 0; }
a { color: #17688a; overflow-wrap: anywhere; }
img, svg { max-width: 100%; height: auto; }
table { width: 100%; border-collapse: collapse; font-size: 13px; margin: 10px 0 14px; }
th, td { padding: 5px 8px; border-bottom: 1px solid #dce3e8; text-align: left; vertical-align: top; }
th { font-weight: 600; color: #243649; border-bottom: 1px solid #8e9ba5; }
.report-record { margin-top: 18px; padding-top: 8px; border-top: 1px solid #dce3e8; font-size: 12px; color: #7a8794; }
.report-record p { margin: 4px 0; }
.report-record a { color: #637485; }
.cell-output-display { overflow-x: auto; }
@media (max-width: 600px) { body { margin: 16px auto; padding: 0 14px; } th, td { padding: 5px; } .report-meta { justify-content: flex-start; } }
</style>


```{=typst}
#set document(title: "Buffered rule", author: "MSE analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#17688a"), it.body))
#block(width: 100%, below: 12pt, inset: (left: 9pt, y: 4pt), stroke: (left: 3pt + rgb("#17688a")))[#text(size: 8pt, weight: "bold", fill: rgb("#17688a"), "Analysis note") \ #text(size: 15pt, weight: "bold", "Buffered rule") \ #text(size: 8.5pt, fill: rgb("#5d6b78"), "MSE analyst · Run 20 (round 1) · Trial years 2022–2036")]
```


## Rule

The buffered rule multiplies the reference catch (73,600 t) by 0.5, 1 and 1.25 when the index ratio is below 0.8, between 0.8 and 1.1, or above 1.1; it then takes 80% of that target and limits changes in advised catch to 15% a year.


## Method

160 trials, 2022–2036, using the cases and saved errors from Prepare MSE. Each year's catch is capped at 40% of the biomass at the start of that year. No assessment is refitted in the simulations.


## Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)
```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Median (line) and 10th–90th percentiles (band) across 160 trials. Dotted line: the limit (B/K = 0.2)."))
```



|Growth                  | Mean catch (t)| AAV (%)|Below 0.2 (%) | B/K 2036|
|:-----------------------|--------------:|-------:|:-------------|--------:|
|Baseline growth         |         58,100|     6.3|0 (0 of 80)   |     0.48|
|Growth dip and recovery |         49,600|     8.7|0 (0 of 80)   |     0.49|

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Mean catch: mean annual catch over trials. AAV: average annual variation, the sum of absolute year-to-year catch changes (from the reference catch) as % of total catch. Below 0.2: % of trials (count in brackets) with B/K below the limit in at least one year. B/K 2036: median at the end of 2036."))
```

Median catch falls from 62,500 t in 2022 to 58,900 t in 2036. The harvest-rate cap never reduced the catch.


## Next step

The results go to the MSE summary, which compares the three rules.

*Inputs:* Prepare MSE (MSE analyst, Run 16).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code b3c67c5f](https://github.com/kyuhank/cpue-workflow-mse/commit/b3c67c5f05a260bf3d1164c2b402ca4acfdeb31e) · [Workflow 108ccd92](https://github.com/kyuhank/cpue-workflow-demo/commit/108ccd92fc77929b51d60de646f4f1d9ad14284b) · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
