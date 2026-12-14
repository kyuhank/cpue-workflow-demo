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
        #set page(background: image("report-watermark.svg", width: 100%, height: 100%), header: align(right, text(size: 7pt, weight: "bold", tracking: 0.8pt, fill: rgb("#a6442e"), "DEMONSTRATION – NOT FOR MANAGEMENT USE")))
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
body::before { content: "DEMONSTRATION – not for management use"; position: fixed; top: 50%; left: 50%; transform: translate(-50%, -50%) rotate(-50deg); font-size: 44px; font-weight: 700; color: rgba(166, 68, 46, 0.13); white-space: nowrap; pointer-events: none; z-index: 10; }
.demo-strip { margin: 0 0 10px; font-size: 11px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; color: #a6442e; text-align: right; }
.report-head { margin: 0 0 16px; }
.report-head .kind { margin: 0; font-size: 11px; font-weight: 700; letter-spacing: 0.08em; }
.report-head h1 { font-size: 23px; font-weight: 650; line-height: 1.25; margin: 2px 0 0; }
.report-head .meta { font-size: 13px; color: #5d6b78; margin: 3px 0 0; }
.kind-data { border-bottom: 2px solid #2f6b4f; padding-bottom: 7px; }
.kind-data .kind, .kind-data ~ h2 { color: #2f6b4f; }
.kind-analysis { border-left: 4px solid #17688a; padding: 3px 0 3px 12px; }
.kind-analysis .kind, .kind-analysis ~ h2 { color: #17688a; }
.kind-summary { background: #f3f0f7; border-radius: 4px; padding: 10px 14px; }
.kind-summary .kind, .kind-summary ~ h2 { color: #6b4f8a; }
.kind-report { text-align: center; }
.kind-report .kind, .kind-report ~ h2 { color: #1f3a5f; }
.kind-report h1 { font-size: 27px; }
.kind-report .subtitle { margin: 4px 0 10px; color: #5d6b78; }
.report-meta { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 6px 18px; margin: 0; padding: 7px 0; border-top: 2px solid #1f3a5f; border-bottom: 1px solid #1f3a5f; text-align: left; }
.report-meta dt { font-size: 11px; color: #5d6b78; }
.report-meta dd { margin: 0; font-size: 13px; }
.report-box { background: #eef2f7; border-radius: 3px; padding: 9px 14px; margin: 12px 0; }
.report-box.outline { background: none; border: 1.5px solid #1f3a5f; }
.report-box .box-title { font-weight: 700; margin: 0 0 4px; }
.report-box ol, .report-box ul { margin: 0; padding-left: 20px; }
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
@media (max-width: 600px) { body { margin: 16px auto; padding: 0 14px; } body::before { font-size: 22px; } th, td { padding: 5px; } .report-meta { justify-content: flex-start; } }
</style>


```{=typst}
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#1f3a5f"), it.body))
#align(center)[#text(size: 7.5pt, weight: "bold", tracking: 1.2pt, fill: rgb("#1f3a5f"), "STAGE REPORT · ASSESSMENT TEAM TO MSE TEAM")]
#v(2pt)
#align(center)[#text(size: 17pt, weight: "bold", "Albacore stock assessment with a teaching model")]
#align(center)[#text(size: 10pt, fill: rgb("#5d6b78"), "A short report for the management trials team")]
#v(4pt)
#line(length: 100%, stroke: 1.5pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "Assessment analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "Assessment report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 17 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Data") \ #text(size: 9pt, "2000–2021")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "14 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
```

```{=typst}
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, fill: rgb("#eef2f7"))[#text(weight: "bold", "Key results")
+ #text("Four cases were fitted: CPUE index A or B, with r fixed at 0.25 and 0.3 per year.")
+ #text("Estimated K ranges from 823,000 t to 1,030,000 t. Biomass at the start of 2021 is between 0.39 and 0.50 of K.")
+ #text("With r = 0.25, index B gives a K 8.7% lower than index A and a 2021 B/K of 0.40 against 0.50. Raising r from 0.25 to 0.3 lowers K by 13.5% but changes 2021 B/K by only 0.01.")
+ #text("All fits converged and passed the numerical checks.")
]
```


## 1 Data

Each case uses one CPUE index from the CPUE report and the annual catch series (2000–2021), in tonnes. Selected-fleet CPUE and stock-wide catches are combined only to illustrate the workflow.


## 2 Methods

Schaefer surplus-production model with annual steps. Biomass starts at carrying capacity K. Only K is estimated, by least squares on the log index; catchability q follows directly from K. The intrinsic growth rate r is fixed in each case. Index B assumes 1% a year effort creep, so it declines faster than index A.


## 3 Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)

|Case |Index | r (/y)|     K (t)| B/K 2021| MSY (t)| K vs A1 (%)| B/K vs A1 (%)| MSY vs A1 (%)|
|:----|:-----|------:|---------:|--------:|-------:|-----------:|-------------:|-------------:|
|A1   |A     |   0.25| 1,030,000|    0.501|  64,300|         0.0|           0.0|           0.0|
|A2   |A     |   0.30|   890,000|    0.495|  66,800|       -13.5|          -1.2|           3.8|
|B1   |B     |   0.25|   939,000|    0.398|  58,700|        -8.7|         -20.5|          -8.7|
|B2   |B     |   0.30|   823,000|    0.394|  61,700|       -20.1|         -21.3|          -4.1|


MSY is rK/4. Percent columns compare each case with A1. With r = 0.25, index B gives a K 8.7% lower than index A and a 2021 B/K of 0.40 against 0.50. Raising r from 0.25 to 0.3 lowers K by 13.5% but changes 2021 B/K by only 0.01.


## Checks

All fits converged and passed the numerical checks; the calculation finished without errors.


## 4 Limitations

This is a teaching model. Growth is fixed rather than estimated, there are no confidence intervals, and the fits have not been checked against a real stock assessment.


## 5 Handover to the MSE team

```{=typst}
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, stroke: 1pt + rgb("#1f3a5f"))[#text(weight: "bold", "Handover")
- #text("All four fitted cases (r, K, q and current biomass) are handed over in this run's saved results.")
- #text("The MSE team uses them as simulated stocks, with equal weight.")
- #text("Checksums of every input and output are in the run record.")
- #text("Demonstration only: not for management use.")
]
```

Data: public aggregated WCPFC/SPC statistics; see the record below for sources.

*Inputs:* Compare assessments (Assessment analyst, Run 15 (round 1)).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 7d532c7c](https://github.com/kyuhank/fisheries-workflow-assessment-demo/commit/7d532c7c4327a8bc601ad36cd6f812540bf57d7f) · [Workflow 900b809e](https://github.com/kyuhank/fisheries-workflow-demo/commit/900b809ea18d2787847eb5feb446dc50647a259e) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
