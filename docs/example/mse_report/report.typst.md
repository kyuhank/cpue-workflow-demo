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
#align(center)[#text(size: 7.5pt, weight: "bold", tracking: 1.2pt, fill: rgb("#1f3a5f"), "STAGE REPORT · MSE TEAM TO MANAGERS")]
#v(2pt)
#align(center)[#text(size: 17pt, weight: "bold", "Management trials of three harvest rules")]
#align(center)[#text(size: 10pt, fill: rgb("#5d6b78"), "A short report for managers, for discussion")]
#v(4pt)
#line(length: 100%, stroke: 1.5pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "MSE analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "MSE report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 22 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "14 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
```

```{=typst}
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, fill: rgb("#eef2f7"))[#text(weight: "bold", "Key results")
+ #text("Three harvest rules were tested on the same 160 simulated futures of 15 years.")
+ #text("Constant catch gives the highest mean catch (69,900 t per year). Buffered rule leaves the stock highest (median final B/K 0.53). Constant catch has the most trials below the threshold (57.5%).")
+ #text("The trials show the trade-off between catch and stock status; they are not advice.")
]
```


## 1 Trials

Each rule starts from the four fitted assessment cases, under two growth scenarios. All rules use the same saved errors and cases, so differences come from the rules alone. Each year's catch is capped at 40% of starting biomass. No assessment is refitted during the trials.


## 2 Harvest rules

Constant catch: keep catch at its recent mean. Index rule: scale catch by the three-year mean observed index. Buffered rule: apply an index step and 80% catch buffer; limit annual advice changes to 15%.


## 3 Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)

|Rule           | Mean catch (t/y)| Final B/K| Below 0.2 (%)| Catch change (%)| Capped trials|
|:--------------|----------------:|---------:|-------------:|----------------:|-------------:|
|Constant catch |           69,870|     0.155|          57.5|             1.77|            79|
|Index rule     |           62,660|     0.424|           0.0|             6.71|             0|
|Buffered rule  |           57,500|     0.528|           0.0|             6.39|             0|


*Reading the table:* final B/K is the median over trials in the last year. Below 0.2 is the share of trials with B/K under 0.2 in any year. Catch change is the total year-to-year change in catch as a percentage of total catch. Capped trials are those where the catch asked for by the rule was cut by the 40% harvest-rate cap.


## Checks

The calculation finished without errors.


## 4 Limitations

The trials use a simple teaching model with made-up error levels. The four cases are not weighted by how likely they are, and the trial fractions are not calibrated management risks.


## 5 Handover

```{=typst}
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, stroke: 1pt + rgb("#1f3a5f"))[#text(weight: "bold", "Handover")
- #text("These results are for discussing how harvest rules can be compared.")
- #text("Checksums of every input and output are in the run record.")
- #text("Demonstration only: not for management use.")
]
```

Data: public aggregated WCPFC/SPC statistics; see the record below for sources.

*Inputs:* MSE results summary (MSE analyst, Run 21 (round 1)).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 07d19c61](https://github.com/kyuhank/fisheries-workflow-mse-demo/commit/07d19c614437eaf56ca923ab075da1a82080551f) · [Workflow 7c80d101](https://github.com/kyuhank/fisheries-workflow-demo/commit/7c80d1014b3839aa482813e6ea08d2694fb71c5c) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
