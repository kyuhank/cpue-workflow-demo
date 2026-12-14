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
<p class="demo-strip">DEMONSTRATION – not for management use</p><header class="report-head kind-report"><p class="kind">STAGE REPORT · CPUE TEAM TO ASSESSMENT TEAM</p><h1>Albacore longline CPUE indices, 2000–2021</h1><p class="subtitle">A short report for the assessment team</p><dl class="report-meta"><div><dt>Prepared by</dt><dd>CPUE analyst</dd></div><div><dt>Job</dt><dd>CPUE report</dd></div><div><dt>Run</dt><dd>Run 14 (round 1)</dd></div><div><dt>Data</dt><dd>2000–2021</dd></div><div><dt>Date</dt><dd>14 December 2026</dd></div></dl></header>
```

```{=html}
<div class="report-box"><p class="box-title">Key results</p><ol><li>Two standardised CPUE indices (A and B) were estimated from 132 aggregated longline records.</li><li>Both indices equal 1 in their first year. In 2021 index A is 0.56 and index B is 0.50. The largest difference in any year is 0.08 (2018). Most of the gap comes from the 1% a year effort creep assumed for index B.</li><li>Both models converged and passed the numerical checks.</li></ol></div>
```


## 1 Data

Public aggregated longline records: Fiji fleet; six observed cell–quarter strata, 2000–2021. Catch is the number of albacore caught; effort is the number of hooks set.


## 2 Methods

Index A: Quasipoisson GLM with year and cell–quarter stratum effects. Index B: Quasipoisson GLM with year and quarter effects. Both use log(hooks) as an offset. The index for each year is the average predicted catch per 1,000 hooks over the six fixed strata, each given equal weight. Nominal CPUE is shown for comparison (nominal = 1,000 × annual fish / annual hooks). The relative index passed to assessment equals 1 in its first year (2000).

Index B assumes effort creep of 1% a year: each hook is taken to catch 1% more than a hook set a year earlier. The rate is assumed, not estimated; it makes the index fall about 1% a year faster than it would without creep.

No effort filter was applied.


## 3 Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)

<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Index </th>
   <th style="text-align:right;"> Records used </th>
   <th style="text-align:right;"> Records dropped </th>
   <th style="text-align:right;"> Dispersion </th>
   <th style="text-align:right;"> Final-year index </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> A </td>
   <td style="text-align:right;"> 132 </td>
   <td style="text-align:right;"> 0 </td>
   <td style="text-align:right;"> 1,213 </td>
   <td style="text-align:right;"> 0.563 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 132 </td>
   <td style="text-align:right;"> 0 </td>
   <td style="text-align:right;"> 3,011 </td>
   <td style="text-align:right;"> 0.499 </td>
  </tr>
</tbody>
</table>


Dispersion (Pearson statistic divided by residual degrees of freedom) is 1,213 and 3,011. Values far above 1 mean much more variation than a Poisson model assumes; the quasipoisson fit allows for this.


## Checks

Both models converged; largest score residual 4.241e-13 (should be near zero); the calculation finished without errors.


## 4 Limitations

The index covers one fleet in a few fixed areas, not the whole stock. The records are aggregated, so vessel effects cannot be estimated. No confidence intervals are given. The effort creep rate for index B is a teaching assumption; the true rate for this fleet is unknown. Data used: Fiji fleet; six observed cell–quarter strata, 2000–2021.


## 5 Handover to the assessment team

```{=html}
<div class="report-box outline"><p class="box-title">Handover</p><ul><li>Indices A and B are handed over in this run's saved results, each scaled to 1 in its first year.</li><li>The assessment fits each index with two fixed growth rates.</li><li>Checksums of every input and output are in the run record.</li><li>Demonstration only: not for management use.</li></ul></div>
```

Data: public aggregated WCPFC/SPC statistics; see the record below for sources.

*Inputs:* Compare CPUE results (CPUE analyst, Run 09 (round 1)).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code 49144407](https://github.com/kyuhank/fisheries-workflow-cpue-demo/commit/491444079d404f1829896b5b73dd239031f0d539) · [Workflow 900b809e](https://github.com/kyuhank/fisheries-workflow-demo/commit/900b809ea18d2787847eb5feb446dc50647a259e) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
