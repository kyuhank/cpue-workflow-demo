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
<p class="caption">Medians across 160 trials. Dotted line: the trial limit, B/K = 0.2.</p>
```



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Rule </th>
   <th style="text-align:right;"> Mean catch (t) </th>
   <th style="text-align:right;"> Median catch (t) </th>
   <th style="text-align:right;"> Change (%) </th>
   <th style="text-align:right;"> Below 0.2 (%) </th>
   <th style="text-align:right;"> B/K 2036 </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> Constant catch </td>
   <td style="text-align:right;"> 60,500 </td>
   <td style="text-align:right;"> 62,100 </td>
   <td style="text-align:right;"> 4.6 </td>
   <td style="text-align:right;"> 77 </td>
   <td style="text-align:right;"> 0.07 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> Index rule </td>
   <td style="text-align:right;"> 58,000 </td>
   <td style="text-align:right;"> 58,600 </td>
   <td style="text-align:right;"> 7.2 </td>
   <td style="text-align:right;"> 7 </td>
   <td style="text-align:right;"> 0.36 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> Buffered rule </td>
   <td style="text-align:right;"> 53,800 </td>
   <td style="text-align:right;"> 56,000 </td>
   <td style="text-align:right;"> 7.5 </td>
   <td style="text-align:right;"> 0 </td>
   <td style="text-align:right;"> 0.49 </td>
  </tr>
</tbody>
</table>

```{=html}
<p class="caption">Catch: mean annual catch of each trial, then the mean or median across trials. Change: sum of absolute year-to-year catch changes, from the reference catch on, as % of total catch (mean across trials). Below 0.2: % of trials with B/K below 0.2 (the trial limit) in at least one year. B/K 2036: median at the end of 2036.</p>
```

The reference catch (73,600 t) is above MSY in all four cases. Held constant, it leaves median B/K at 0.07 in 2036, and B/K falls below the trial limit, B/K = 0.2, at least once in 77% of trials. The harvest-rate cap reduces the catch in 113 of 160 trials, and median catch is 28,400 t in 2036. The index rule and the buffered rule end with median B/K of 0.36 and 0.49, for 4% and 11% less mean catch than constant catch; median catch in 2036 is 53,900 t and 58,900 t. The buffered rule does not give steadier catches than the index rule (change 7.5% against 7.2%): when the index crosses a step, its catch moves by up to 15% a year. Its buffer lowers the catch level, not its variability.


## Next step

The MSE report sets out these results for discussion.

*Inputs:* Buffered rule (MSE analyst, Run 20, round 1); Constant catch (MSE analyst, Run 18, round 1); Index rule (MSE analyst, Run 19, round 1).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code 7ac83a31](https://github.com/kyuhank/cpue-workflow-mse/commit/7ac83a3124e3120e465692ef565e9c957c51da84) · [Workflow f25ba871](https://github.com/kyuhank/cpue-workflow-demo/commit/f25ba871f10fb7ebaf7a56d3021f674f07a8f5e1) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
