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


```{=html}
<p class="demo-strip">DEMONSTRATION – not for management use</p><header class="report-head kind-report"><p class="kind">STAGE REPORT · MSE TEAM TO MANAGERS</p><h1>Management trials of three harvest rules</h1><p class="subtitle">A short report for managers, for discussion</p><dl class="report-meta"><div><dt>Prepared by</dt><dd>MSE analyst</dd></div><div><dt>Job</dt><dd>MSE report</dd></div><div><dt>Run</dt><dd>Run 22 (round 1)</dd></div><div><dt>Date</dt><dd>14 December 2026</dd></div></dl></header>
```

```{=html}
<div class="report-box"><p class="box-title">Key results</p><ol><li>Three harvest rules were tested on the same 160 simulated futures of 15 years.</li><li>Constant catch gives the most catch (mean 60,500 t a year) but leaves the stock lowest (final B/K 0.07). Buffered rule leaves the stock highest (final B/K 0.49) for 11% less catch. Constant catch also has the steadiest catches, but in 77% of trials B/K falls below 0.2 at least once.</li><li>The trials show the trade-off between catch and stock status; they are not advice.</li></ol></div>
```


## 1 Trials

Each rule starts from the four fitted assessment cases, under two growth scenarios. All rules use the same saved errors and cases, so differences come from the rules alone. Each year's catch is capped at 40% of starting biomass. No assessment is refitted during the trials.


## 2 Harvest rules

Constant catch keeps the catch at the reference catch (73,600 t) every year, whatever the index does. Index rule scales the reference catch by the mean observed index over the last three years divided by its reference level, up to 2 times the reference catch. Buffered rule multiplies the reference catch by 0.5, 1 and 1.25 when the index ratio is below 0.8, between 0.8 and 1.1, or above 1.1; it then takes 80% of that target and limits changes in advised catch to 15% a year.


## 3 Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)Lines are medians across trials; the dotted line is the limit, B/K = 0.2.



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Rule </th>
   <th style="text-align:right;"> Mean catch (t/y) </th>
   <th style="text-align:right;"> Median (t/y) </th>
   <th style="text-align:right;"> Change (%) </th>
   <th style="text-align:right;"> Above limit (%) </th>
   <th style="text-align:right;"> Final B/K </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> Constant catch </td>
   <td style="text-align:right;"> 60,500 </td>
   <td style="text-align:right;"> 62,100 </td>
   <td style="text-align:right;"> 4.56 </td>
   <td style="text-align:right;"> 23 </td>
   <td style="text-align:right;"> 0.074 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> Index rule </td>
   <td style="text-align:right;"> 58,000 </td>
   <td style="text-align:right;"> 58,600 </td>
   <td style="text-align:right;"> 7.23 </td>
   <td style="text-align:right;"> 93 </td>
   <td style="text-align:right;"> 0.359 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> Buffered rule </td>
   <td style="text-align:right;"> 53,800 </td>
   <td style="text-align:right;"> 56,000 </td>
   <td style="text-align:right;"> 7.50 </td>
   <td style="text-align:right;"> 100 </td>
   <td style="text-align:right;"> 0.487 </td>
  </tr>
</tbody>
</table>


*Reading the table:* mean and median catch are per year, across trials. Change is the total year-to-year change in catch as a percentage of total catch, a measure of catch variability. Above limit is the share of trials in which B/K never fell below the limit reference point of 0.2. Final B/K is the median in the last trial year.


## Checks

The calculation finished without errors.


## 4 Limitations

The trials use a simple teaching model with made-up error levels. The four cases are not weighted by how likely they are, and the trial fractions are not calibrated management risks.


## 5 Handover

```{=html}
<div class="report-box outline"><p class="box-title">Handover</p><ul><li>These results are for discussing how harvest rules can be compared.</li><li>Checksums of every input and output are in the run record.</li><li>Demonstration only: not for management use.</li></ul></div>
```

Data: public aggregated WCPFC/SPC statistics; see the record below for sources.

*Inputs:* MSE results summary (MSE analyst, Run 21 (round 1)).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code c674419e](https://github.com/kyuhank/fisheries-workflow-mse-demo/commit/c674419e91519bf6051341643cd710d35eb57ffe) · [Workflow 900b809e](https://github.com/kyuhank/fisheries-workflow-demo/commit/900b809ea18d2787847eb5feb446dc50647a259e) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
