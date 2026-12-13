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
#block(width: 100%, fill: rgb("#eef3f6"), inset: (x: 9pt, y: 7pt), radius: 3pt, below: 9pt)[#text(size: 14pt, weight: "bold", "MSE report") \ #text(size: 8.5pt, fill: rgb("#637485"), "Job mse_report · MSE analyst · Run 001 · Data 2022–2036")]
```

Summarises the management trials of the three harvest rules.

![](report_files/figure-typst/unnamed-chunk-1-1.svg)

|Rule           |Mean catch (t/y) |Final B/K |Below 0.2 (%) |Catch change (%) |Capped trials |
|:--------------|:----------------|:---------|:-------------|:----------------|:-------------|
|Constant catch |69,870           |0.1548    |57.5          |1.769            |79            |
|Index rule     |62,660           |0.4239    |0             |6.707            |0             |
|Buffered rule  |57,500           |0.5276    |0             |6.388            |0             |


**Checks:** Run completed without errors.

Final B/K is the trial median; below-threshold counts trials with any low-biomass year. Catch change includes the first change from reference catch. Capped trials had requested catch above the biomass guardrail. 160 trials per rule; 15 future years; 4 fitted cases; 2 growth scenarios. All rules use the same saved errors and cases, with equal case/scenario weights. Realised catch is capped at 40% of starting biomass. Dotted line: B/K = 0.2. 

Constant catch holds the reference catch; the index rule follows recent observed CPUE; the buffered rule adds its saved step, buffer and annual change limit. No assessment is refitted during the trials.

**Scope:** these illustrative trials use simplified fitted cases and errors; trial fractions are not calibrated management risks.

**Inputs used:** MSE results summary (MSE analyst, Run 001).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: `report-data.json` · `record.json` · [Code 467732d2](https://github.com/kyuhank/fisheries-workflow-mse-demo/commit/467732d2cc35fec9dcefda2cb54144e3ac37310d) · [Workflow 15ae74db](https://github.com/kyuhank/fisheries-workflow-demo/commit/15ae74db161cb4d648a717dc174813db79eebd9f) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
