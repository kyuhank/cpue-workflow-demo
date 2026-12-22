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
#set document(title: "Management trials of three harvest control rules", author: "MSE analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#1f3a5f"), it.body))
#text(size: 16pt, weight: "bold", "Management trials of three harvest control rules")
\ #text(size: 10pt, fill: rgb("#5d6b78"), "Report for discussion of the method")
#v(2pt)
#line(length: 100%, stroke: 1.2pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "MSE analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "MSE report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 22 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "22 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
```


## Summary

1. The reference catch (73,600 t) is above MSY in all four cases. Held constant, it leaves median B/K at 0.07 in 2036, and B/K falls below the trial limit, B/K = 0.2, at least once in 77% of trials. The harvest-rate cap reduces the catch in 113 of 160 trials, and median catch is 28,400 t in 2036.
2. The index rule and the buffered rule end with median B/K of 0.36 and 0.49, for 4% and 11% less mean catch than constant catch; median catch in 2036 is 53,900 t and 58,900 t.
3. The buffered rule does not give steadier catches than the index rule (change 7.5% against 7.2%): when the index crosses a step, its catch moves by up to 15% a year. Its buffer lowers the catch level, not its variability.


## 1 Trials

Each rule is tested on the four fitted assessment cases under two growth scenarios: r as estimated, or r reduced by 30% in 2022–2027. Each combination has 20 replicates, giving 160 trials over 2022–2036. All rules use the same saved errors, so differences come from the rules alone. The reference catch, 73,600 t, is the mean catch of 2019–2021; it is above MSY in all four cases (MSY 58,700–66,800 t), so biomass is expected to decline under a constant catch at this level. Each year's catch is capped at 40% of the biomass at the start of that year. No assessment is refitted during the trials.


## 2 Harvest control rules

Constant catch sets the catch at the reference catch (73,600 t) every year, whatever the index does. The index rule scales the reference catch by the mean observed index over the last three years divided by its 2019–2021 mean (the reference level), up to twice the reference catch. The buffered rule multiplies the reference catch by 0.5, 1 and 1.25 when the index ratio is below 0.8, between 0.8 and 1.1, or above 1.1; it then takes 80% of that target and limits changes in advised catch to 15% a year.


## 3 Results

![](report_files/figure-typst/unnamed-chunk-1-1.svg)
```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Figure 1. Medians across 160 trials. Dotted line: the trial limit, B/K = 0.2."))
```

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Table 1. Catch and stock status under each rule."))
```



|Rule           | Mean catch (t)| Median catch (t)| Change (%)| Below 0.2 (%)| B/K 2036|
|:--------------|--------------:|----------------:|----------:|-------------:|--------:|
|Constant catch |         60,500|           62,100|        4.6|            77|     0.07|
|Index rule     |         58,000|           58,600|        7.2|             7|     0.36|
|Buffered rule  |         53,800|           56,000|        7.5|             0|     0.49|

```{=typst}
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Catch: mean annual catch of each trial, then the mean or median across trials. Change: sum of absolute year-to-year catch changes, from the reference catch on, as % of total catch (mean across trials). Below 0.2: % of trials with B/K below 0.2 (the trial limit) in at least one year. B/K 2036: median at the end of 2036."))
```


## 4 Limitations

The trials use a simple model with assumed error levels (growth CV 20%, index CV 15%). The four cases are not weighted by how likely they are, so the trial percentages are not calibrated risks. The results differ from the 2024 South Pacific albacore assessment (Teears et al. 2024, WCPFC-SC20-2024/SA-WP-02) and say nothing about the status of the stock.

*Inputs:* Compare MSE results (MSE analyst, Run 21, round 1).

```{=typst}
#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
```

Saved files: report-data.json · record.json · [Code 09818e31](https://github.com/kyuhank/cpue-workflow-mse/commit/09818e316457165c971cd9fec19f096c6abb6467) · [Workflow 09491bc4](https://github.com/kyuhank/cpue-workflow-demo/commit/09491bc4725239f98bf30afade27ee16cd221853) · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. [WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip](https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip) · [YB_WCPFC_2026-02-25.zip](https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip).

```{=typst}
]
```
