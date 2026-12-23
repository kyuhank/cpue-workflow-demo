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
<p class="demo-strip">Teaching example with public data; not management advice</p><header class="report-head kind-report"><h1>Albacore stock assessment with a teaching model</h1><p class="subtitle">Report to the MSE analysts</p><dl class="report-meta"><div><dt>Prepared by</dt><dd>Assessment analyst</dd></div><div><dt>Job</dt><dd>Assessment report</dd></div><div><dt>Run</dt><dd>Run 17 (round 1)</dd></div><div><dt>Data</dt><dd>2000–2021</dd></div><div><dt>Date</dt><dd>23 December 2026</dd></div></dl></header>
```


## Summary

1. Estimated K ranges from 823,000 t to 1,030,000 t. B/K at the start of 2021 ranges from 0.39 to 0.50.
2. With r = 0.25, index B gives a K 8.7% lower than index A, and 2021 B/K of 0.40 against 0.50.
3. Raising r from 0.25 to 0.30 lowers K by 13.5% (index A) and 12.4% (index B) and changes 2021 B/K by at most 0.006. The sum of squares hardly changes with r (0.436 against 0.434 for index A; 0.465 against 0.467 for index B), so the fit cannot tell these values of r apart: the change in K is the trade-off between r and K, and MSY changes by 3.8% and 5.1%.


## 1 Data

Each case uses one CPUE index from the CPUE report and the annual catch series (2000–2021), in tonnes. The index comes from one fleet and the catches from the whole stock; stock-wide catches are paired with that index only to show the workflow. The catch series contains nominal estimates; discards enter totals only from 2017.


## 2 Methods

Schaefer surplus-production model with annual steps. Biomass in 2000 is set equal to the carrying capacity K, so B/K is measured against that starting biomass. Only K is estimated, by least squares on the log index; catchability q is estimated in closed form given K. The intrinsic growth rate r is fixed at 0.25 and 0.30 per year, giving four cases. MSY = rK/4.


## 3 Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)
```{=html}
<p class="caption">Figure 1. Left: B/K at the start of each year for the four cases. Right: difference in B/K from case A1.</p>
```

```{=html}
<p class="caption">Table 1. Estimated K, MSY, B/K at the start of the final year and the log-index sum of squares (SS).</p>
```



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Case </th>
   <th style="text-align:left;"> Index </th>
   <th style="text-align:right;"> r (per year) </th>
   <th style="text-align:right;"> K (t) </th>
   <th style="text-align:right;"> MSY (t) </th>
   <th style="text-align:right;"> B/K start 2021 </th>
   <th style="text-align:right;"> Log-index SS </th>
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
   <td style="text-align:right;"> 0.436 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> A2 </td>
   <td style="text-align:left;"> A </td>
   <td style="text-align:right;"> 0.30 </td>
   <td style="text-align:right;"> 890,000 </td>
   <td style="text-align:right;"> 66,800 </td>
   <td style="text-align:right;"> 0.49 </td>
   <td style="text-align:right;"> 0.434 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B1 </td>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 0.25 </td>
   <td style="text-align:right;"> 939,000 </td>
   <td style="text-align:right;"> 58,700 </td>
   <td style="text-align:right;"> 0.40 </td>
   <td style="text-align:right;"> 0.465 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B2 </td>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 0.30 </td>
   <td style="text-align:right;"> 823,000 </td>
   <td style="text-align:right;"> 61,700 </td>
   <td style="text-align:right;"> 0.39 </td>
   <td style="text-align:right;"> 0.467 </td>
  </tr>
</tbody>
</table>



## Checks

All fits converged with K away from its bounds.


## 4 Limitations

This is a teaching model. Biomass in 2000 is assumed equal to K, so B/K is relative to that year's biomass rather than a known unfished level. Growth r is fixed, not estimated, and the fit cannot distinguish the two values tried. The four cases are a sensitivity analysis, not an uncertainty interval. This is not the South Pacific albacore assessment (Teears et al. 2024, WCPFC-SC20-2024/SA-WP-02) and says nothing about the status of the stock.


## 5 Handed to the MSE

For each case, r, K, q and the biomass after the last catch. The MSE uses the four fits, with equal weight, as operating models.

*Inputs:* Compare assessments (Assessment analyst, Run 15).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code 5dd070ca](https://github.com/kyuhank/cpue-workflow-assessment/commit/5dd070ca198378251c28fd6189c956d77f49c654) · [Workflow 1d5f0f69](https://github.com/kyuhank/cpue-workflow-demo/commit/1d5f0f69c89e1726e6918e69d077582c5865d990) · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
