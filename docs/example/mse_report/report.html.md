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
<p class="demo-strip">Teaching example with public data; not management advice</p><header class="report-head kind-report"><h1>MSE simulations of three harvest control rules</h1><p class="subtitle">Report for discussion of the method</p><dl class="report-meta"><div><dt>Prepared by</dt><dd>MSE analyst</dd></div><div><dt>Job</dt><dd>MSE report</dd></div><div><dt>Run</dt><dd>Run 22 (round 1)</dd></div><div><dt>Date</dt><dd>23 December 2026</dd></div></dl></header>
```


## Summary

1. The reference catch (73,600 t) is above MSY in all four cases. B/K falls below the limit (B/K = 0.2) under constant catch in 45 of 80 trials with baseline growth and 78 of 80 trials with growth dip and recovery; the index rule in 11 of 80 trials with growth dip and recovery; the buffered rule in none.
2. The buffered rule gives up 7% and 8% of the mean catch of the index rule (baseline growth; growth dip and recovery).
3. The buffered rule gives steadier catches than the index rule under baseline growth (AAV 6.3% against 6.7%), but not under growth dip and recovery (AAV 8.7% against 7.7%): when the index crosses one of its steps, the catch moves by up to the annual change limit.


## 1 Simulations

Each rule is tested on the four fitted assessment cases under two growth scenarios: r as estimated, or r reduced by 30% in 2022–2027. Each combination has 20 replicates, giving 160 trials over 2022–2036. All rules use the same saved errors, so differences come from the rules alone. The reference catch, 73,600 t, is the mean catch of 2019–2021; it is above MSY in all four cases (MSY 58,700–66,800 t), so biomass is expected to decline under a constant catch at this level. Each year's catch is capped at 40% of the biomass at the start of that year. No assessment is refitted in the simulations.


## 2 Harvest control rules

Constant catch sets the catch at the reference catch (73,600 t) every year, whatever the index does. The index rule scales the reference catch by the mean observed index over the last three years divided by its 2019–2021 mean (the reference level), up to twice the reference catch. The buffered rule multiplies the reference catch by 0.5, 1 and 1.25 when the index ratio is below 0.8, between 0.8 and 1.1, or above 1.1; it then takes 80% of that target and limits changes in advised catch to 15% a year.


## 3 Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)
```{=html}
<p class="caption">Figure 1. Medians across 160 trials. Dotted line: the limit (B/K = 0.2).</p>
```

```{=html}
<p class="caption">Table 1. Catch and stock status under each rule and growth scenario.</p>
```



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Growth </th>
   <th style="text-align:left;"> Rule </th>
   <th style="text-align:right;"> Mean catch (t) </th>
   <th style="text-align:right;"> AAV (%) </th>
   <th style="text-align:left;"> Below 0.2 (%) </th>
   <th style="text-align:right;"> B/K 2036 </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> Baseline growth </td>
   <td style="text-align:left;"> Constant catch </td>
   <td style="text-align:right;"> 65,000 </td>
   <td style="text-align:right;"> 3.1 </td>
   <td style="text-align:left;"> 56 (45 of 80) </td>
   <td style="text-align:right;"> 0.14 </td>
  </tr>
  <tr>
   <td style="text-align:left;">  </td>
   <td style="text-align:left;"> Index rule </td>
   <td style="text-align:right;"> 62,200 </td>
   <td style="text-align:right;"> 6.7 </td>
   <td style="text-align:left;"> 0 (0 of 80) </td>
   <td style="text-align:right;"> 0.39 </td>
  </tr>
  <tr>
   <td style="text-align:left;">  </td>
   <td style="text-align:left;"> Buffered rule </td>
   <td style="text-align:right;"> 58,100 </td>
   <td style="text-align:right;"> 6.3 </td>
   <td style="text-align:left;"> 0 (0 of 80) </td>
   <td style="text-align:right;"> 0.48 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> Growth dip and recovery </td>
   <td style="text-align:left;"> Constant catch </td>
   <td style="text-align:right;"> 56,000 </td>
   <td style="text-align:right;"> 6.0 </td>
   <td style="text-align:left;"> 98 (78 of 80) </td>
   <td style="text-align:right;"> 0.06 </td>
  </tr>
  <tr>
   <td style="text-align:left;">  </td>
   <td style="text-align:left;"> Index rule </td>
   <td style="text-align:right;"> 53,700 </td>
   <td style="text-align:right;"> 7.7 </td>
   <td style="text-align:left;"> 14 (11 of 80) </td>
   <td style="text-align:right;"> 0.34 </td>
  </tr>
  <tr>
   <td style="text-align:left;">  </td>
   <td style="text-align:left;"> Buffered rule </td>
   <td style="text-align:right;"> 49,600 </td>
   <td style="text-align:right;"> 8.7 </td>
   <td style="text-align:left;"> 0 (0 of 80) </td>
   <td style="text-align:right;"> 0.49 </td>
  </tr>
</tbody>
</table>

```{=html}
<p class="caption">Mean catch: mean annual catch over trials. AAV: average annual variation, the sum of absolute year-to-year catch changes (from the reference catch) as % of total catch. Below 0.2: % of trials (count in brackets) with B/K below the limit in at least one year. B/K 2036: median at the end of 2036.</p>
```


## 4 Limitations

The trials use a simple model with assumed error levels (growth CV 20%, index CV 15%). The four cases and two growth scenarios are not weighted by how likely they are, so the percentages of trials are not calibrated probabilities. The results say nothing about the status of the stock.

*Inputs:* Compare MSE results (MSE analyst, Run 21).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code b3c67c5f](https://github.com/kyuhank/cpue-workflow-mse/commit/b3c67c5f05a260bf3d1164c2b402ca4acfdeb31e) · [Workflow 108ccd92](https://github.com/kyuhank/cpue-workflow-demo/commit/108ccd92fc77929b51d60de646f4f1d9ad14284b) · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
