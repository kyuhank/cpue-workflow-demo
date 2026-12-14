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
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#17688a"), it.body))
#block(width: 100%, below: 12pt, inset: (left: 9pt, y: 4pt), stroke: (left: 3pt + rgb("#17688a")))[#text(size: 7.5pt, weight: "bold", tracking: 0.9pt, fill: rgb("#17688a"), "ANALYSIS NOTE · WORKING DOCUMENT") \ #text(size: 15pt, weight: "bold", "Prepare MSE") \ #text(size: 8.5pt, fill: rgb("#5d6b78"), "MSE analyst · Run 16 (round 1) · Data to 2021")]
```


## Purpose

Set up the management trials. The four fitted assessment cases become simulated stocks, and the random errors are fixed so every harvest rule faces the same futures.


## Trial design



|Case          | First future year| Starting B/K| Reference catch (t/y)|
|:-------------|-----------------:|------------:|---------------------:|
|Assessment A1 |              2022|        0.495|                73,590|
|Assessment A2 |              2022|        0.491|                73,590|
|Assessment B1 |              2022|        0.477|                73,590|
|Assessment B2 |              2022|        0.474|                73,590|


Each rule is tested on 4 cases × 2 growth scenarios (Baseline growth and Growth dip and recovery) × 20 trials = 160 trials, over 15 future years. Growth error CV 0.2; index observation error CV 0.15. Random seed 20260915.


## Checks

160 saved error streams match the trial design; the calculation finished without errors.


## Next step

The constant catch, index and buffered rules run on these same trials.

*Inputs:* Assessment A1 (Assessment analyst, Run 10 (round 1)); Assessment A2 (Assessment analyst, Run 11 (round 1)); Assessment B1 (Assessment analyst, Run 12 (round 1)); Assessment B2 (Assessment analyst, Run 13 (round 1)).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 07d19c61](https://github.com/kyuhank/fisheries-workflow-mse-demo/commit/07d19c614437eaf56ca923ab075da1a82080551f) · [Workflow 90167267](https://github.com/kyuhank/fisheries-workflow-demo/commit/901672671156e3f5f0fe71fba1c02cc7cc0a1724) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
