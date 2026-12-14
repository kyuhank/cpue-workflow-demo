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
      title: toc_title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#set page(background: image("report-watermark.svg", width: 100%, height: 100%), header: align(right, text(size: 7pt, weight: "bold", tracking: 0.8pt, fill: rgb("#a6442e"), "DEMONSTRATION – NOT FOR MANAGEMENT USE")))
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

#show heading: it => block(above: 10pt, below: 5pt, text(size: 10.5pt, weight: "bold", fill: rgb("#1f3a5f"), it.body))
#align(center)[#text(size: 7.5pt, weight: "bold", tracking: 1.2pt, fill: rgb("#1f3a5f"), "STAGE REPORT · CPUE TEAM TO ASSESSMENT TEAM")]
#v(2pt)
#align(center)[#text(size: 17pt, weight: "bold", "Albacore longline CPUE indices, 2000–2021")]
#align(center)[#text(size: 10pt, fill: rgb("#5d6b78"), "A short report for the assessment team")]
#v(4pt)
#line(length: 100%, stroke: 1.5pt + rgb("#1f3a5f"))
#v(-4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr, 1fr), column-gutter: 8pt, [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Prepared by") \ #text(size: 9pt, "CPUE analyst")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Job") \ #text(size: 9pt, "CPUE report")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Run") \ #text(size: 9pt, "Run 14 (round 1)")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Data") \ #text(size: 9pt, "2000–2021")], [#text(size: 7.5pt, fill: rgb("#5d6b78"), "Date") \ #text(size: 9pt, "14 December 2026")])
#v(-4pt)
#line(length: 100%, stroke: 0.5pt + rgb("#1f3a5f"))
#v(4pt)
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, fill: rgb("#eef2f7"))[#text(weight: "bold", "Key results")
+ #text("Two standardised CPUE indices (A and B) were estimated from 132 aggregated longline records.")
+ #text("Both indices equal 1 in their first year. In 2021 index A is 0.56 and index B is 0.50. The largest difference in any year is 0.08 (2018). Most of the gap comes from the 1% a year effort creep assumed for index B.")
+ #text("Both models converged and passed the numerical checks.")
]
= 1 Data
<data>
Public aggregated longline records: Fiji fleet; six observed cell--quarter strata, 2000--2021. Catch is the number of albacore caught; effort is the number of hooks set.

= 2 Methods
<methods>
Index A: Quasipoisson GLM with year and cell--quarter stratum effects. Index B: Quasipoisson GLM with year and quarter effects. Both use log(hooks) as an offset. The index for each year is the average predicted catch per 1,000 hooks over the six fixed strata, each given equal weight. Nominal CPUE is shown for comparison (nominal = 1,000 × annual fish / annual hooks). The relative index passed to assessment equals 1 in its first year (2000).

Index B assumes effort creep of 1% a year: each hook is taken to catch 1% more than a hook set a year earlier. The rate is assumed, not estimated; it makes the index fall about 1% a year faster than it would without creep.

No effort filter was applied.

= 3 Results
<results>
#box(image("report_files/figure-typst/unnamed-chunk-1-1.svg"))

#table(
  columns: 5,
  align: (left,right,right,right,right,),
  table.header([Index], [Records used], [Records dropped], [Dispersion], [Final-year index],),
  table.hline(),
  [A], [132], [0], [1,213], [0.563],
  [B], [132], [0], [3,011], [0.499],
)
Dispersion (Pearson statistic divided by residual degrees of freedom) is 1,213 and 3,011. Values far above 1 mean much more variation than a Poisson model assumes; the quasipoisson fit allows for this.

= Checks
<checks>
Both models converged; largest score residual 4.241e-13 (should be near zero); the calculation finished without errors.

= 4 Limitations
<limitations>
The index covers one fleet in a few fixed areas, not the whole stock. The records are aggregated, so vessel effects cannot be estimated. No confidence intervals are given. The effort creep rate for index B is a teaching assumption; the true rate for this fleet is unknown. Data used: Fiji fleet; six observed cell--quarter strata, 2000--2021.

= 5 Handover to the assessment team
<handover-to-the-assessment-team>
#block(width: 100%, breakable: false, inset: (x: 10pt, y: 8pt), radius: 2pt, below: 10pt, stroke: 1pt + rgb("#1f3a5f"))[#text(weight: "bold", "Handover")
- #text("Indices A and B are handed over in this run's saved results, each scaled to 1 in its first year.")
- #text("The assessment fits each index with two fixed growth rates.")
- #text("Checksums of every input and output are in the run record.")
- #text("Demonstration only: not for management use.")
]
Data: public aggregated WCPFC/SPC statistics; see the record below for sources.

#emph[Inputs:] Compare CPUE results (CPUE analyst, Run 09 (round 1)).

#block(above: 12pt, width: 100%, stroke: (top: 0.5pt + rgb("#dce3e8")), inset: (top: 5pt))[
#set text(size: 7.5pt, fill: rgb("#7a8794"))
Saved files: report-data.json · record.json · #link("https://github.com/kyuhank/fisheries-workflow-cpue-demo/commit/491444079d404f1829896b5b73dd239031f0d539")[Code 49144407] · #link("https://github.com/kyuhank/fisheries-workflow-demo/commit/4f4b211633a1c86332d36e1ecfd6c693bae8b232")[Workflow 4f4b2116] · Image 9dea950a713b.

Data: WCPFC/SPC public statistics. #link("https://www.wcpfc.int/sites/default/files/2026-04/WCPFC_L_PUBLIC_BY_YY_QTR_FLAG.zip")[Source 1] · #link("https://www.wcpfc.int/sites/default/files/2026-03/YB_WCPFC_2026-02-25.zip")[Source 2].

]



