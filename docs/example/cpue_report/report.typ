// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)
        show figure.where(kind: kind): set figure(outlined: false)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}




#let article(
  title: none,
  subtitle: none,
  authors: none,
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  title-size: 1.5em,
  subtitle-size: 1.25em,
  heading-family: none,
  heading-weight: "bold",
  heading-style: "normal",
  heading-color: black,
  heading-line-height: 0.65em,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  lof: false,
  lof-title: none,
  lot: false,
  lot-title: none,
  doc,
) = {
  // Set document metadata for PDF accessibility
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
   }

  let has-title-block = title != none or (authors != none and authors != ()) or date != none or abstract != none
  if has-title-block {
    place(
      top,
      float: true,
      scope: "parent",
      clearance: 4mm,
      block(below: 1em, width: 100%)[

        #if title != none {
          align(center, block(inset: 2em)[
            #set par(leading: heading-line-height) if heading-line-height != none
            #set text(font: heading-family) if heading-family != none
            #set text(weight: heading-weight)
            #set text(style: heading-style) if heading-style != "normal"
            #set text(fill: heading-color) if heading-color != black

            #text(size: title-size)[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
            #(if subtitle != none {
              parbreak()
              text(size: subtitle-size)[#subtitle]
            })
          ])
        }

        #if authors != none and authors != () {
          let count = authors.len()
          let ncols = calc.min(count, 3)
          grid(
            columns: (1fr,) * ncols,
            row-gutter: 1.5em,
            ..authors.map(author =>
                align(center)[
                  #author.name \
                  #author.affiliation \
                  #author.email
                ]
            )
          )
        }

        #if date != none {
          align(center)[#block(inset: 1em)[
            #date
          ]]
        }

        #if abstract != none {
          block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
          ]
        }
      ]
    )
  }

  if toc {
    let title = if toc_title == none {
      auto
    } else {
      toc_title
    }
    block(above: 0em, below: 2em)[
    #outline(
      title: title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  if lof {
    block(above: 0em, below: 2em)[
    #outline(title: lof-title, target: figure.where(kind: "quarto-float-fig"));
    ]
  }

  if lot {
    block(above: 0em, below: 2em)[
    #outline(title: lot-title, target: figure.where(kind: "quarto-float-tbl"));
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#set text(fill: rgb("#243649"), hyphenate: false)
#set par(leading: 0.62em, justify: false)
#show link: set text(fill: rgb("#17688a"))
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "a4",
  margin: (x: 16mm,y: 15mm,),
  numbering: "1",
  columns: 1,
)

#show: doc => article(
  lang: "en",
  region: "NZ",
  font: ("DejaVu Sans",),
  fontsize: 9.5pt,
  toc_title: [Table of contents],
  toc_depth: 3,
  doc,
)

#set document(title: "Albacore longline CPUE indices, 2000–2021", author: "CPUE analyst")
#set page(header: align(right, text(size: 7pt, fill: rgb("#7a8794"), "Teaching example with public data; not management advice")))
#set par(justify: false)
#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#1f3a5f"), it.body))
#text(size: 16pt, weight: "bold", "Albacore longline CPUE indices, 2000–2021")
\ #text(size: 10pt, fill: rgb("#5d6b78"), "Report to the assessment team")
#v(2pt)
#line(length: 100%, stroke: 1.2pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "CPUE analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "CPUE report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 14 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Data") \ #text(size: 9pt, "2000–2021")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "23 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
= Summary
<summary>
+ Two standardised CPUE indices (A and B) were estimated from 132 aggregated longline records. Both indices are lowest in 2020 (0.39 and 0.35) and end at 0.56 (A) and 0.50 (B) in 2021, relative to 2000. The largest difference in any year is 0.08 (2018).
+ Without the assumed creep, index B would be 0.61 in 2021 (index A: 0.56); the creep lowers it by 19% by 2021. The mean absolute difference between the indices is 0.05 with the creep and 0.03 without it. The remaining difference comes from fitting quarter rather than cell--quarter stratum effects.

= 1 Data
<data>
Public aggregated longline records: Fiji fleet; six observed cell--quarter strata, 2000--2021. Catch is the number of albacore caught; effort is the number of hooks set.

= 2 Methods
<methods>
Index A: Quasi-Poisson GLM with year and cell--quarter stratum effects. Index B: Quasi-Poisson GLM with year and quarter effects. Both use log(hooks) as an offset. The index for each year is the average predicted catch per 1,000 hooks over the six fixed strata, each given equal weight. Nominal CPUE is shown for comparison (nominal = 1,000 × annual fish / annual hooks). The relative index passed to assessment equals 1 in its first year (2000).

Index B assumes effort creep of 1% a year: each hook is taken to catch 1% more than a hook set a year earlier. The rate is assumed, not estimated; it makes the index fall about 1% a year faster than it would without creep.

= 3 Results
<results>
#box(image("report_files/figure-typst/unnamed-chunk-1-1.svg"))

#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Figure 1. Standardised index (solid) and nominal CPUE (dashed), each relative to 2000. Index B includes the assumed effort creep; nominal CPUE does not."))
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Table 1. Records used and the final-year relative index for each analysis."))
#table(
  columns: 4,
  align: (left,right,right,right,),
  table.header([Index], [Records used], [Dispersion], [Index 2021],),
  table.hline(),
  [A], [132], [1,213], [0.56],
  [B], [132], [3,011], [0.50],
)
#block(above: 2pt, below: 8pt, text(size: 8pt, fill: rgb("#4d5b68"), "Dispersion: Pearson chi-squared / residual degrees of freedom; the quasi-Poisson fit scales the Poisson variance by this factor. Values far above 1 mean the counts vary much more than Poisson."))
= Checks
<checks>
Both models converged in 4 and 5 iterations (105 and 107 residual degrees of freedom).

= 4 Limitations
<limitations>
The index covers one fleet in six fixed cell--quarter strata, not the whole stock. The records are aggregated, so vessel effects cannot be estimated, and the indices have no confidence intervals. The creep rate for index B is a choice, not an estimate.

= 5 Handed to the assessment team
<handed-to-the-assessment-team>
Indices A and B, each scaled to 1 in 2000. The assessment fits each index with two fixed growth rates.

#emph[Inputs:] Compare CPUE results (CPUE analyst, Run 09).

#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
Saved files: report-data.json · record.json · #link("https://github.com/kyuhank/cpue-workflow-cpue/commit/15c995b078dcfbf359390ddcf13ff0a87ef24b17")[Code 15c995b0] · #link("https://github.com/kyuhank/cpue-workflow-demo/commit/1d5f0f69c89e1726e6918e69d077582c5865d990")[Workflow 1d5f0f69] · Image 95bed2c974a1.

Data: WCPFC/SPC public statistics. #link("https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip")[WCPFC\_L\_PUBLIC\_BY\_YY\_QTR\_FLAG.zip] · #link("https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip")[YB\_WCPFC\_2026-02-25.zip].

]



