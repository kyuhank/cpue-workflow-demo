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
#set document(title: "Compare assessments", author: "Assessment analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#6b4f8a"), it.body))
#block(width: 100%, below: 12pt, inset: (x: 10pt, y: 8pt), radius: 3pt, fill: rgb("#f3f0f7"))[#text(size: 8pt, weight: "bold", fill: rgb("#6b4f8a"), "Comparison note") \ #text(size: 15pt, weight: "bold", "Compare assessments") \ #text(size: 8.5pt, fill: rgb("#5d6b78"), "Assessment analyst · Run 15 (round 1) · Data 2000–2021")]
```


## Purpose

Compare the four assessment fits: two CPUE indices (A and B), each with two fixed growth rates.


## Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)
```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Left: B/K for each case. Right: difference in B/K from case A1."))
```



|Case |Index | r (per year)|     K (t)| MSY (t)| B/K start 2021| Log-index SS| K vs A1 (%)|
|:----|:-----|------------:|---------:|-------:|--------------:|------------:|-----------:|
|A1   |A     |         0.25| 1,030,000|  64,300|           0.50|        0.436|         0.0|
|A2   |A     |         0.30|   890,000|  66,800|           0.49|        0.434|       -13.5|
|B1   |B     |         0.25|   939,000|  58,700|           0.40|        0.465|        -8.7|
|B2   |B     |         0.30|   823,000|  61,700|           0.39|        0.467|       -20.1|

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "MSY = rK/4 for the Schaefer model. B/K before the last year's catch; the fit notes give it after that catch. Last column: change in K from case A1."))
```

With r = 0.25, index B gives a K 8.7% lower than index A, and 2021 B/K of 0.40 against 0.50. Raising r from 0.25 to 0.30 lowers K by 13.5% (index A) and 12.4% (index B) and changes 2021 B/K by at most 0.006. The sum of squares hardly changes with r (0.436 against 0.434 for index A; 0.465 against 0.467 for index B), so the fit cannot tell these values of r apart: the change in K is the trade-off between r and K, and MSY changes by 3.8% and 5.1%.


## Checks

All fits converged with K away from its bounds.


## Next step

All four fits go to the MSE as operating models.

*Inputs:* Assessment A1 (Assessment analyst, Run 10); Assessment A2 (Assessment analyst, Run 11); Assessment B1 (Assessment analyst, Run 12); Assessment B2 (Assessment analyst, Run 13).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 5dd070ca](https://github.com/kyuhank/cpue-workflow-assessment/commit/5dd070ca198378251c28fd6189c956d77f49c654) · [Workflow 108ccd92](https://github.com/kyuhank/cpue-workflow-demo/commit/108ccd92fc77929b51d60de646f4f1d9ad14284b) · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
