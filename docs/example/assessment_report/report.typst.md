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
      x: 15mm
      y: 13mm
    fontsize: 9.5pt
    mainfont: DejaVu Sans
    fig-format: svg
    keep-typ: true
    toc: false
    include-in-header:
      text: |
        #set page(background: image("report-watermark.svg", width: 100%, height: 100%))
        #set text(fill: rgb("#243649"))
        #show link: set text(fill: rgb("#17688a"))
execute:
  echo: false
  warning: false
  message: false
  fig-width: 8
  fig-height: 2.7
---

<style>
body { max-width: 860px; margin: 24px auto; padding: 0 22px; font: 15px/1.45 system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; color: #243649; background: #fff; }
body::before { content: "DEMONSTRATION - teaching models, public aggregated data, not stock advice"; position: fixed; top: 50%; left: 50%; transform: translate(-50%, -50%) rotate(-30deg); font-size: 24px; font-weight: 700; color: rgba(36, 54, 73, 0.08); white-space: nowrap; pointer-events: none; z-index: 10; }
.report-band { background: #eef3f6; border-left: 4px solid #1779a0; border-radius: 4px; padding: 9px 14px; margin: 0 0 14px; }
.report-band h1 { font-size: 22px; font-weight: 600; line-height: 1.25; margin: 0; }
.report-band p { font-size: 13px; color: #637485; margin: 3px 0 0; }
p { margin: 10px 0; }
a { color: #17688a; overflow-wrap: anywhere; }
img, svg { max-width: 100%; height: auto; }
table { width: 100%; border-collapse: collapse; font-size: 13px; margin: 10px 0 14px; }
th, td { padding: 5px 8px; border-bottom: 1px solid #dce3e8; text-align: left; vertical-align: top; }
th { font-weight: 600; color: #243649; }
.report-record { margin-top: 18px; padding-top: 8px; border-top: 1px solid #dce3e8; font-size: 12px; color: #7a8794; }
.report-record p { margin: 4px 0; }
.report-record a { color: #637485; }
.cell-output-display { overflow-x: auto; }
@media (max-width: 600px) { body { margin: 16px auto; padding: 0 14px; } body::before { font-size: 14px; } th, td { padding: 5px; } }
</style>


```{=typst}
#block(width: 100%, fill: rgb("#eef3f6"), inset: (x: 9pt, y: 7pt), radius: 3pt, below: 9pt)[#text(size: 14pt, weight: "bold", "Assessment report") \ #text(size: 8.5pt, fill: rgb("#637485"), "Job assessment_report · Assessment analyst · Run 001 · Data 2000–2021")]
```

Summarises the four assessment fits for the management trials.

![](report_files/figure-typst/unnamed-chunk-1-1.svg)

|Case          |Fixed r (/y) |Capacity K (t) |Final B/K |
|:-------------|:------------|:--------------|:---------|
|Assessment A1 |0.25         |1,029,000      |0.5011    |
|Assessment A2 |0.3          |890,200        |0.4949    |
|Assessment B1 |0.25         |1,012,000      |0.4845    |
|Assessment B2 |0.3          |877,700        |0.4792    |


**Checks:** Run completed without errors; all fits converged and passed numerical checks.

B/K uses each case's carrying capacity. Fitted parameters and next-year biomass pass to management trial preparation.

Schaefer fits start biomass at K and fit K/q to annual log indices, with r fixed in each case and catches in tonnes.

**Scope:** selected-fleet CPUE and stock-wide catches are combined only to illustrate the workflow.

**Inputs used:** Compare assessments (Assessment analyst, Run 001).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: `report-data.json` · `record.json` · [Code 5ac9b0b1](https://github.com/kyuhank/fisheries-workflow-assessment-demo/commit/5ac9b0b1e253d193fc16f913578da49d32cac46e) · [Workflow 26bc5f2f](https://github.com/kyuhank/fisheries-workflow-demo/commit/26bc5f2f291366e6d7df92db7824296e6d8ed052) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
