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


```{=html}
<header class="report-band"><h1>CPUE report</h1><p>Job cpue_report · CPUE analyst · Run 001 · Data 2000–2021</p></header>
```

Summarises both CPUE analyses for the assessment team.

![](report_files/figure-html/unnamed-chunk-1-1.svg)

<table>
 <thead>
  <tr>
   <th style="text-align:left;"> Analysis </th>
   <th style="text-align:left;"> Records used </th>
   <th style="text-align:left;"> Records dropped </th>
   <th style="text-align:left;"> Dispersion </th>
   <th style="text-align:left;"> Final-year index </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> A </td>
   <td style="text-align:left;"> 132 </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> 1,213 </td>
   <td style="text-align:left;"> 0.5626 </td>
  </tr>
  <tr>
   <td style="text-align:left;"> B </td>
   <td style="text-align:left;"> 132 </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> 3,011 </td>
   <td style="text-align:left;"> 0.6146 </td>
  </tr>
</tbody>
</table>


**Checks:** Run completed without errors; both models converged; largest score residual 4.241e-13.

Quasipoisson GLM: year + cell–quarter stratum; Quasipoisson GLM: year + quarter. Nominal = 1,000 × annual fish / annual hooks; both curves use the same selected records. Arithmetic mean of response-scale predictions with equal fixed stratum weights. The relative index passed to assessment equals one in its first year.

Final-year index is the last standardised value relative to its first year. Dispersion is Pearson residual sum of squares / residual df.

**Scope:** Fiji fleet; six observed cell–quarter strata, 2000–2021; aggregate records without vessel effects or confidence intervals.

**Inputs used:** Compare CPUE results (CPUE analyst, Run 001).

```{=html}
<footer class="report-record">
```

[Saved results](report-data.json) · [Run record](record.json) · [Code a4fe358e](https://github.com/kyuhank/fisheries-workflow-cpue-demo/commit/a4fe358e1ca4400556ca7ca9ec14af098e9ea61d) · [Workflow 15ae74db](https://github.com/kyuhank/fisheries-workflow-demo/commit/15ae74db161cb4d648a717dc174813db79eebd9f) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [Source 1](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [Source 2](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=html}
</footer>
```
