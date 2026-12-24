// ASCII-only coverage keeps non-ASCII symbols (±, ×, Ω, ℃, →, etc.) unified in the Japanese font
#let latin_cover = regex("[\u{0000}-\u{007F}]")
#let make_fonts(latin, ja, fallback: "Cambria Math") = (
  (if latin != none { ((name: latin, covers: latin_cover),) } else { () })
    + (ja,)
    + (if fallback != none { (fallback,) } else { () })
)

// cover generator
#let cover(
  title: "Experiment Title",
  experiment_date: "2021/1/1",
  group: "1A",
  author_id: "A00B000C",
  author: "Namename",
  submission_date: "2021/12/31",
  latin_font: "Arial",
  ja_font: "Yu Gothic",
) = {
  let cover_fonts = make_fonts(latin_font, ja_font)
  set document(
    title: title,
    author: if type(author) == str { author } else { () },
  )
  page(paper: "a4", numbering: none)[
    #set text(font: cover_fonts, lang: "ja", weight: "bold", ligatures: false)
    #set par(spacing: 2.2em)
    #set align(center)
    #v(25%)

    #text(
      size: 35pt,
      weight: "bold",
      title,
    )
    #v(15%)

    実験日: #experiment_date

    提出者: #group #author_id \
    #author

    提出日: #submission_date
  ]
}

// reference item
#let bibitem(body) = {
  figure(
    kind: "bib",
    numbering: "1)",
    supplement: none,
    body,
  )
}

#let setup(
  body,
  latin_serif: "Times New Roman",
  ja_serif: "Yu Mincho",
  latin_sans: "Arial",
  ja_sans: "Yu Gothic",
  mono_font: "BIZ UDGothic",
  math_font: "Cambria Math",
) = {
  let serif_fonts = make_fonts(latin_serif, ja_serif, fallback: math_font)
  let sans_fonts = make_fonts(latin_sans, ja_sans, fallback: math_font)
  let mono_fonts = (mono_font, ja_sans, "DejaVu Sans Mono")
  let math_fonts = (math_font, "New Computer Modern Math", ja_serif)

  // page settings
  set page(
    paper: "a4",
    numbering: "1",
    margin: (top: 35.01mm, bottom: 30mm, left: 30mm, right: 30mm),
  )

  // text, math, and code settings
  set text(font: serif_fonts, size: 10.5pt, lang: "ja", ligatures: false)
  show math.equation: set text(font: math_fonts)
  show raw: set text(font: mono_fonts, ligatures: false)

  // paragraph settings
  set par(
    leading: 1.1em,
    justify: true,
    first-line-indent: (amount: 1em, all: true),
    spacing: 1.2em,
  )

  // heading settings
  show heading: it => {
    set block(below: 2em)
    let sizes = (16pt, 14pt, 13pt)
    set text(
      font: sans_fonts,
      size: sizes.at(it.level - 1, default: 10.5pt),
      weight: "bold",
      ligatures: false,
    )
    it
  }
  set heading(numbering: (..nums) => {
    let pos = nums.pos()
    if pos.len() == 1 {
      numbering("1.", ..pos)
    }
  })

  // figure settings
  show figure: it => {
    set block(above: 2em)
    set text(font: sans_fonts, size: 10pt, weight: "bold", ligatures: false)
    set align(left)
    it
  }
  show figure.where(kind: table): set figure.caption(position: top)

  // reference settings
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "bib" {
      context {
        let num = counter(figure.where(kind: "bib")).at(it.target).first()
        super[#link(it.target)[#text(fill: red)[#num\)]]]
      }
    } else {
      it
    }
  }

  body
}
