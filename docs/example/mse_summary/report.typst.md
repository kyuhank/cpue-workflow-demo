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


```{=typst}
#set document(title: "Compare MSE results", author: "MSE analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#6b4f8a"), it.body))
#block(width: 100%, below: 12pt, inset: (x: 10pt, y: 8pt), radius: 3pt, fill: rgb("#f3f0f7"))[#text(size: 8pt, weight: "bold", fill: rgb("#6b4f8a"), "Comparison note") \ #text(size: 15pt, weight: "bold", "Compare MSE results") \ #text(size: 8.5pt, fill: rgb("#5d6b78"), "MSE analyst · Run 21 (round 1) · Trial years 2022–2036")]
```


## Purpose

Compare the three harvest control rules on the same simulated futures.


## Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)
```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Medians across 160 trials. Dotted line: the trial limit, B/K = 0.2."))
```



|Rule           | Mean catch (t)| Median catch (t)| Change (%)| Below 0.2 (%)| B/K 2036|
|:--------------|--------------:|----------------:|----------:|-------------:|--------:|
|Constant catch |         60,500|           62,100|        4.6|            77|     0.07|
|Index rule     |         58,000|           58,600|        7.2|             7|     0.36|
|Buffered rule  |         53,800|           56,000|        7.5|             0|     0.49|

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Catch: mean annual catch of each trial, then the mean or median across trials. Change: sum of absolute year-to-year catch changes, from the reference catch on, as % of total catch (mean across trials). Below 0.2: % of trials with B/K below 0.2 (the trial limit) in at least one year. B/K 2036: median at the end of 2036."))
```

The reference catch (73,600 t) is above MSY in all four cases. Held constant, it leaves median B/K at 0.07 in 2036, and B/K falls below the trial limit, B/K = 0.2, at least once in 77% of trials. The harvest-rate cap reduces the catch in 113 of 160 trials, and median catch is 28,400 t in 2036. The index rule and the buffered rule end with median B/K of 0.36 and 0.49, for 4% and 11% less mean catch than constant catch; median catch in 2036 is 53,900 t and 58,900 t. The buffered rule does not give steadier catches than the index rule (change 7.5% against 7.2%): when the index crosses a step, its catch moves by up to 15% a year. Its buffer lowers the catch level, not its variability.


## Next step

The MSE report sets out these results for discussion.

*Inputs:* Buffered rule (MSE analyst, Run 20, round 1); Constant catch (MSE analyst, Run 18, round 1); Index rule (MSE analyst, Run 19, round 1).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 09818e31](https://github.com/kyuhank/cpue-workflow-mse/commit/09818e316457165c971cd9fec19f096c6abb6467) · [Workflow 09491bc4](https://github.com/kyuhank/cpue-workflow-demo/commit/09491bc4725239f98bf30afade27ee16cd221853) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
