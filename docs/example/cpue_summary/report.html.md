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
<p class="demo-strip">Teaching example with public data; not management advice</p><header class="report-head kind-summary"><p class="kind">Comparison note</p><h1>Compare CPUE results</h1><p class="meta">CPUE analyst · Run 09 (round 1) · Data 2000–2021</p></header>
```


## Purpose

Compare CPUE indices A and B before they go to the assessment.

Data: Fiji fleet; six observed cell–quarter strata, 2000–2021. The public records are aggregated by fleet, cell and quarter, so there are no vessel effects.


## Results

![](report_files/figure-html/unnamed-chunk-1-1.svg)
```{=html}
<p class="caption">Standardised indices, each scaled to 1 in its first year.</p>
```



<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Index </th>
   <th style="text-align:right;"> Records used </th>
   <th style="text-align:right;"> Records dropped </th>
   <th style="text-align:right;"> Dispersion </th>
   <th style="text-align:right;"> Index 2021 </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> A </td>
   <td style="text-align:right;"> 132 </td>
   <td style="text-align:right;"> 0 </td>
   <td style="text-align:right;"> 1,213 </td>
   <td style="text-align:right;"> 0.56 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B </td>
   <td style="text-align:right;"> 132 </td>
   <td style="text-align:right;"> 0 </td>
   <td style="text-align:right;"> 3,011 </td>
   <td style="text-align:right;"> 0.50 </td>
  </tr>
</tbody>
</table>

```{=html}
<p class="caption">Dispersion: Pearson chi-squared divided by the residual degrees of freedom, the quasi-Poisson scale (variance = dispersion × mean).</p>
```

Both indices fall from 1 in 2000 to 0.56 (index A) and 0.50 (index B) in 2021. The largest difference in any year is 0.08 (2018). Without the assumed creep, index B would be 0.61 in 2021 (index A: 0.56); the creep lowers it by 19% by 2021. The mean absolute difference between the indices is 0.05 with the creep and 0.03 without it. The remaining difference comes from fitting quarter rather than cell–quarter stratum effects.


## Checks

Both models converged; largest absolute score at the estimates 4e-13.


## Next step

Both indices go to the assessment team. The CPUE report sets out the methods and results.

*Inputs:* CPUE analysis A (CPUE analyst, Run 05, round 1); CPUE analysis B (CPUE analyst, Run 06, round 1).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code 14e9cda2](https://github.com/kyuhank/cpue-workflow-cpue/commit/14e9cda23f2db1eef3e4fbb60cb5db71a0732d19) · [Workflow 09491bc4](https://github.com/kyuhank/cpue-workflow-demo/commit/09491bc4725239f98bf30afade27ee16cd221853) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
