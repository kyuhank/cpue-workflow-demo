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
#set document(title: "Albacore longline CPUE indices, 2000–2021", author: "CPUE analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#1f3a5f"), it.body))
#text(size: 16pt, weight: "bold", "Albacore longline CPUE indices, 2000–2021")
\ #text(size: 10pt, fill: rgb("#5d6b78"), "Report to the assessment team")
#v(2pt)
#line(length: 100%, stroke: 1.2pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "CPUE analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "CPUE report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 10 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Data") \ #text(size: 9pt, "2000–2021")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "22 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
```


## Summary

1. Two standardised CPUE indices (A and B) were estimated from 132 aggregated longline records. Both indices fall from 1 in 2000 to 0.56 (index A) and 0.50 (index B) in 2021. The largest difference in any year is 0.08 (2018).
2. Without the assumed creep, index B would be 0.61 in 2021 (index A: 0.56); the creep lowers it by 19% by 2021. The mean absolute difference between the indices is 0.05 with the creep and 0.03 without it. The remaining difference comes from fitting quarter rather than cell–quarter stratum effects.


## 1 Data

Public aggregated longline records: Fiji fleet; six observed cell–quarter strata, 2000–2021. Catch is the number of albacore caught; effort is the number of hooks set.


## 2 Methods

Index A: Quasi-Poisson GLM with year and cell–quarter stratum effects. Index B: Quasi-Poisson GLM with year and quarter effects. Both use log(hooks) as an offset. The index for each year is the average predicted catch per 1,000 hooks over the six fixed strata, each given equal weight. Nominal CPUE is shown for comparison (nominal = 1,000 × annual fish / annual hooks). The relative index passed to assessment equals 1 in its first year (2000).

Index B assumes effort creep of 1% a year: each hook is taken to catch 1% more than a hook set a year earlier. The rate is assumed, not estimated; it makes the index fall about 1% a year faster than it would without creep.

No effort filter was applied.


## 3 Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)
```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Figure 1. Standardised index (solid) and nominal CPUE (dashed), each relative to 2000. Index B includes the assumed effort creep; nominal CPUE does not."))
```

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Table 1. Records used and the final-year relative index for each analysis."))
```



|Index | Records used| Records dropped| Dispersion| Index 2021|
|:-----|------------:|---------------:|----------:|----------:|
|A     |          132|               0|      1,213|       0.56|
|B     |          132|               0|      3,011|       0.50|

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Dispersion: Pearson chi-squared divided by the residual degrees of freedom, the quasi-Poisson scale (variance = dispersion × mean)."))
```


## Checks

Both models converged; largest absolute score at the estimates 4e-13.


## 4 Limitations

The index covers one fleet in a few fixed areas, not the whole stock. The records are aggregated, so vessel effects cannot be estimated. No confidence intervals are given. The effort creep rate for index B is assumed; the true rate for this fleet is unknown.


## 5 Handed to the assessment team

Indices A and B, each scaled to 1 in 2000, are in this run's saved results; the run record lists checksums of every input and output. The assessment fits each index with two fixed growth rates.

*Inputs:* Compare CPUE results (CPUE analyst, Run 09, round 1).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 14e9cda2](https://github.com/kyuhank/cpue-workflow-cpue/commit/14e9cda23f2db1eef3e4fbb60cb5db71a0732d19) · [Workflow 09491bc4](https://github.com/kyuhank/cpue-workflow-demo/commit/09491bc4725239f98bf30afade27ee16cd221853) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
