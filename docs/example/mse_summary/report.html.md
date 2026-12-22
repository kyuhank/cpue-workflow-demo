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
<p class="demo-strip">Teaching example with public data; not management advice</p><header class="report-head kind-summary"><p class="kind">Comparison note</p><h1>Compare MSE results</h1><p class="meta">MSE analyst · Run 21 (round 1) · Trial years 2022–2036</p></header>
```


## Purpose

Compare the three harvest control rules on the same simulated futures.


## Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)
```{=html}
<p class="caption">Medians across 160 trials. Dotted line: the limit (B/K = 0.2).</p>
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

The reference catch (73,600 t) is above MSY in all four cases. B/K falls below the limit (B/K = 0.2) under constant catch in 45 of 80 trials with baseline growth and 78 of 80 trials with growth dip and recovery; the index rule in 11 of 80 trials with growth dip and recovery; the buffered rule in none. The buffered rule gives up 7% and 8% of the mean catch of the index rule (baseline growth; growth dip and recovery). The buffered rule gives steadier catches than the index rule under baseline growth (AAV 6.3% against 6.7%), but not under growth dip and recovery (AAV 8.7% against 7.7%): when the index crosses one of its steps, the catch moves by up to the annual change limit.


## Next step

The MSE report sets out these results for discussion.

*Inputs:* Buffered rule (MSE analyst, Run 20); Constant catch (MSE analyst, Run 18); Index rule (MSE analyst, Run 19).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code 52360215](https://github.com/kyuhank/cpue-workflow-mse/commit/523602152af40b197c57fb5146f969fdbf15d9d4) · [Workflow 3ab18258](https://github.com/kyuhank/cpue-workflow-demo/commit/3ab182584bc1809c4680dccabd0e3d4b6dbe09e8) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
