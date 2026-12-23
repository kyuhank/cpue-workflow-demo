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


```{=html}
<p class="demo-strip">Teaching example with public data; not management advice</p><header class="report-head kind-analysis"><p class="kind">Analysis note</p><h1>Prepare MSE</h1><p class="meta">MSE analyst · Run 16 (round 1) · Data to 2021</p></header>
```


## Purpose

Set up the operating models for the MSE simulations, so that every harvest control rule is tested on the same simulated stocks and the same random errors.


## Operating models

The operating models are the four fitted assessments. Each keeps its own K, r and q and starts from its biomass at the start of 2022, after the 2021 catch. Each year r is multiplied by a lognormal error (CV 20%) and the index seen by the rule has a lognormal observation error (CV 15%). The rule sets each year's catch from an index that includes that year's observation, so there is no data lag.



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Model </th>
   <th style="text-align:left;"> Index </th>
   <th style="text-align:right;"> r (per year) </th>
   <th style="text-align:right;"> K (t) </th>
   <th style="text-align:right;"> MSY (t) </th>
   <th style="text-align:right;"> B/K start of 2022 </th>
   <th style="text-align:right;"> Reference catch / MSY </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> A1 </td>
   <td style="text-align:left;"> A </td>
   <td style="text-align:right;"> 0.25 </td>
   <td style="text-align:right;"> 1,030,000 </td>
   <td style="text-align:right;"> 64,300 </td>
   <td style="text-align:right;"> 0.50 </td>
   <td style="text-align:right;"> 1.14 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> A2 </td>
   <td style="text-align:left;"> A </td>
   <td style="text-align:right;"> 0.30 </td>
   <td style="text-align:right;"> 890,000 </td>
   <td style="text-align:right;"> 66,800 </td>
   <td style="text-align:right;"> 0.49 </td>
   <td style="text-align:right;"> 1.10 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B1 </td>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 0.25 </td>
   <td style="text-align:right;"> 939,000 </td>
   <td style="text-align:right;"> 58,700 </td>
   <td style="text-align:right;"> 0.38 </td>
   <td style="text-align:right;"> 1.25 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B2 </td>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 0.30 </td>
   <td style="text-align:right;"> 823,000 </td>
   <td style="text-align:right;"> 61,700 </td>
   <td style="text-align:right;"> 0.38 </td>
   <td style="text-align:right;"> 1.19 </td>
  </tr>
</tbody>
</table>


The reference catch, 73,600 t, is the mean catch of 2019–2021; it is above MSY in all four cases (MSY 58,700–66,800 t), so biomass is expected to decline under a constant catch at this level.

Each rule is tested on 4 models × 2 growth scenarios × 20 replicates = 160 trials, 2022–2036. The growth scenarios are r as estimated and r reduced by 30% in 2022–2027. Each trial has its own seed (160 seeds derived from 20260915). The errors are drawn once and reused for every rule.


## Checks

One saved error stream for each of the 160 trials.


## Next step

The constant catch, index and buffered rules run on these trials.

*Inputs:* Assessment A1 (Assessment analyst, Run 10); Assessment A2 (Assessment analyst, Run 11); Assessment B1 (Assessment analyst, Run 12); Assessment B2 (Assessment analyst, Run 13).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code b3c67c5f](https://github.com/kyuhank/cpue-workflow-mse/commit/b3c67c5f05a260bf3d1164c2b402ca4acfdeb31e) · [Workflow 1d5f0f69](https://github.com/kyuhank/cpue-workflow-demo/commit/1d5f0f69c89e1726e6918e69d077582c5865d990) · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
