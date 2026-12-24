// ASCII-only coverage keeps non-ASCII symbols (±, ×, Ω, ℃, →, etc.) unified in the Japanese font
#let latin_cover = regex("[\u{0000}-\u{007F}]")
#let make_fonts(latin, ja, fallback: "Cambria Math") = (
  (if latin != none { ((name: latin, covers: latin_cover),) } else { () })
    + (ja,)
    + (if fallback != none { (fallback,) } else { () })
)

// Shared sans-serif font state populated by setup() and consumed by report_table()
#let _sans_fonts_state = state("report-sans-fonts", make_fonts("Arial", "Yu Gothic"))

#let _is_empty(val) = {
  val == none or val == "" or (type(val) == array and val.len() == 0)
}

#let _join_items(val, sep: ", ") = {
  if _is_empty(val) {
    none
  } else if type(val) == array {
    let filtered = val.filter(x => not _is_empty(x))
    if filtered.len() == 0 { none } else { filtered.join(sep) }
  } else {
    val
  }
}

#let _resolve_columns(columns, count) = {
  if columns == auto {
    (1fr,) * calc.max(1, count)
  } else if type(columns) == int {
    (1fr,) * calc.max(1, columns)
  } else {
    columns
  }
}

#let _cover_meta(
  experiment_date,
  group,
  author_id,
  author,
  author_label,
  coauthors,
  submission_date,
  inline: false,
) = {
  let exp_text = _join_items(experiment_date)
  let coauthor_text = _join_items(coauthors)
  let id_text = _join_items((group, author_id), sep: " ")
  let has_author = not _is_empty(id_text) or not _is_empty(author)
  let prefix = if not _is_empty(author_label) { [#author_label: ] } else { [] }

  if exp_text != none {
    [実験日: #exp_text]
    parbreak()
  }
  if has_author {
    if inline {
      let who = _join_items((id_text, author), sep: " ")
      [#prefix#who]
    } else if id_text != none and not _is_empty(author) {
      [#prefix#id_text \ #author]
    } else if id_text != none {
      [#prefix#id_text]
    } else {
      [#prefix#author]
    }
    parbreak()
  }
  if coauthor_text != none {
    [共同実験者: #coauthor_text]
    parbreak()
  }
  if not _is_empty(submission_date) {
    [提出日: #submission_date]
    parbreak()
  }
}

// cover / inline title block generator
#let cover(
  title: "Experiment Title",
  subtitle: none,
  experiment_date: "2021/1/1",
  group: "1A",
  author_id: "A00B000C",
  author: "Namename",
  author_label: "提出者",
  coauthors: (),
  submission_date: "2021/12/31",
  layout: "page",
  title_size: auto,
  latin_font: "Arial",
  ja_font: "Yu Gothic",
) = {
  if layout not in ("page", "inline") {
    panic("cover: layout must be \"page\" or \"inline\"")
  }
  let cover_fonts = make_fonts(latin_font, ja_font)
  let resolved_title_size = if title_size == auto {
    if layout == "inline" { 20pt } else { 30pt }
  } else {
    title_size
  }
  set document(
    title: title,
    author: if type(author) == str and author != "" { author } else { () },
  )
  let meta = _cover_meta(
    experiment_date,
    group,
    author_id,
    author,
    author_label,
    coauthors,
    submission_date,
    inline: layout == "inline",
  )

  if layout == "inline" {
    block(width: 100%, below: 1.5em, inset: (bottom: 0.9em), stroke: (bottom: 0.8pt))[
      #set text(font: cover_fonts, lang: "ja", size: 10pt, weight: "regular", ligatures: false)
      #set par(leading: 0.7em, spacing: 0.5em, justify: false, first-line-indent: 0pt)
      #set align(center)
      #text(size: resolved_title_size, weight: "bold", title)
      #if not _is_empty(subtitle) [
        #v(0.35em)
        #text(size: 13pt, weight: "bold", subtitle)
      ]
      #v(0.9em)
      #meta
    ]
  } else {
    page(paper: "a4", numbering: none)[
      #set text(font: cover_fonts, lang: "ja", weight: "bold", ligatures: false)
      #set par(spacing: 2.2em, justify: false, first-line-indent: 0pt)
      #set align(center)
      #v(25%)

      #text(size: resolved_title_size, weight: "bold", title)
      #if not _is_empty(subtitle) [
        #v(0.6em)
        #text(size: 18pt, weight: "bold", subtitle)
      ]
      #v(15%)

      #meta
    ]
  }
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

#let _render_bib_ref(target, bib_style, bib_color) = {
  context {
    let num = counter(figure.where(kind: "bib")).at(target).first()
    let styled = if bib_style == "bracket" {
      text(fill: bib_color)[\[#num\]]
    } else {
      super(text(fill: bib_color)[#num\)])
    }
    [#sym.wj#link(target, styled)]
  }
}

#let _render_eq_ref(it, el) = {
  context {
    let nums = counter(math.equation).at(it.target)
    let num_str = numbering(el.numbering, ..nums)
    let sup = if it.supplement == auto { el.supplement } else { it.supplement }
    link(it.target)[#sup#num_str]
  }
}

#let _heading_numbering(heading_levels) = (..nums) => {
  let pos = nums.pos()
  if heading_levels != none and pos.len() <= heading_levels {
    if pos.len() == 1 {
      numbering("1.", ..pos)
    } else {
      numbering("1.1", ..pos)
    }
  }
}

#let _render_heading(it, sans_fonts) = {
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

#let _validate_setup(page_numbering, bib_style) = {
  if page_numbering not in ("body-only", "include-cover", none) {
    panic("setup: page_numbering must be \"body-only\", \"include-cover\", or none")
  }
  if bib_style not in ("sup", "bracket") {
    panic("setup: bib_style must be \"sup\" or \"bracket\"")
  }
}

#let setup(
  body,
  latin_serif: "Times New Roman",
  ja_serif: "Yu Mincho",
  latin_sans: "Arial",
  ja_sans: "Yu Gothic",
  mono_font: "BIZ UDGothic",
  math_font: "Cambria Math",
  page_numbering: "body-only",
  heading_levels: 1,
  equation_numbering: "(1)",
  bib_style: "sup",
  bib_color: black,
) = {
  _validate_setup(page_numbering, bib_style)
  let serif_fonts = make_fonts(latin_serif, ja_serif, fallback: math_font)
  let sans_fonts = make_fonts(latin_sans, ja_sans, fallback: math_font)
  let mono_fonts = (mono_font, ja_sans, "DejaVu Sans Mono")
  let math_fonts = (math_font, "New Computer Modern Math", ja_serif)

  _sans_fonts_state.update(sans_fonts)

  set page(
    paper: "a4",
    numbering: if page_numbering == none { none } else { "1" },
    number-align: center + bottom,
    margin: (top: 35.01mm, bottom: 30mm, left: 30mm, right: 30mm),
  )
  set text(font: serif_fonts, size: 10.5pt, lang: "ja", ligatures: false)
  show math.equation: set text(font: math_fonts)
  set math.equation(numbering: equation_numbering, supplement: [式])
  show raw: set text(font: mono_fonts, ligatures: false)
  set par(
    leading: 1.1em,
    justify: true,
    first-line-indent: (amount: 1em, all: true),
    spacing: 1.2em,
  )

  show heading: it => _render_heading(it, sans_fonts)
  set heading(numbering: _heading_numbering(heading_levels))

  // Apply gothic bold only to caption, not figure body
  show figure: set block(above: 2em)
  show figure: set align(left)
  show figure.caption: it => {
    set text(font: sans_fonts, size: 10pt, weight: "bold", ligatures: false)
    set par(leading: 0.7em, justify: false, first-line-indent: 0pt)
    set align(left)
    it
  }
  show figure.where(kind: table): set figure.caption(position: top)

  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "bib" {
      _render_bib_ref(it.target, bib_style, bib_color)
    } else if el != none and el.func() == math.equation and el.numbering != none {
      _render_eq_ref(it, el)
    } else {
      it
    }
  }

  if page_numbering == "body-only" { counter(page).update(1) }
  body
}

// section divider for multi-subexperiment reports
#let subexperiment(
  title,
  pagebreak_before: true,
  reset_headings: true,
  reset_figures: false,
  reset_equations: false,
) = {
  if pagebreak_before { pagebreak(weak: true) }
  if reset_headings { counter(heading).update(0) }
  if reset_figures {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
  }
  if reset_equations { counter(math.equation).update(0) }
  block(
    width: 100%,
    above: 2.2em,
    below: 2em,
    stroke: (bottom: 1.2pt),
    inset: (bottom: 0.45em),
  )[
    #show heading: it => {
      set block(above: 0pt, below: 0pt)
      context text(
        font: _sans_fonts_state.get(),
        size: 18pt,
        weight: "bold",
        ligatures: false,
        it.body,
      )
    }
    #heading(level: 1, numbering: none, title)
  ]
}

// manually numbered equation without advancing auto equation counter
#let eq_manual(num, body) = {
  math.equation(
    block: true,
    numbering: _ => num,
    {
      counter(math.equation).update(n => calc.max(0, n - 1))
      body
    },
  )
}

#let _render_figure_cell(item) = {
  if type(item) == dictionary {
    let cell_body = item.at("body", default: none)
    let cell_label = item.at("label", default: none)
    block(width: 100%)[
      #set par(leading: 0.6em, justify: false, first-line-indent: 0pt)
      #set align(center)
      #cell_body
      #if not _is_empty(cell_label) [
        #v(3pt)
        #text(size: 9pt, weight: "regular")[#cell_label]
      ]
    ]
  } else {
    block(width: 100%)[
      #set align(center)
      #item
    ]
  }
}

// grid of multiple panels inside a single figure
#let figure_grid(items, columns: auto, gutter: 8pt, caption: none, kind: image) = {
  let cols = _resolve_columns(columns, items.len())
  figure(
    grid(
      columns: cols,
      column-gutter: gutter,
      row-gutter: gutter,
      align: top + center,
      ..items.map(_render_figure_cell),
    ),
    kind: kind,
    caption: caption,
  )
}

// side-by-side grid of small independent table figures
#let table_grid(items, columns: auto, gutter: 12pt) = {
  let cols = _resolve_columns(columns, items.len())
  block(width: 100%, above: 1.5em, below: 1.2em)[
    #grid(
      columns: cols,
      column-gutter: gutter,
      row-gutter: gutter,
      align: top + left,
      ..items.map(it => {
        show figure: set block(above: 0pt)
        it
      }),
    )
  ]
}

// Excel-style native Typst table wrapper
#let report_table(
  columns: auto,
  align: auto,
  header_rows: 1,
  font_size: 9.5pt,
  ..args,
) = {
  assert(
    type(header_rows) == int and header_rows >= 0,
    message: "report_table: header_rows must be a non-negative integer",
  )
  let named = args.named()
  let pos_args = args.pos()
  assert(
    pos_args.len() > 0,
    message: "report_table: at least one cell or table.header is required",
  )
  let resolved_align = if align == auto { center + horizon } else { align }
  let inset = named.at("inset", default: (x: 7pt, y: 5pt))
  let default_stroke = (_, y) => (
    top: if y == 0 {
      1.2pt
    } else if header_rows > 0 and y == header_rows {
      0.8pt
    } else {
      0.4pt
    },
    bottom: 0.4pt,
    left: 0.4pt,
    right: 0.4pt,
  )
  let use_default_stroke = "stroke" not in named
  let stroke = named.at("stroke", default: default_stroke)
  let fill = named.at(
    "fill",
    default: (_, y) => if y < header_rows { luma(240) } else { none },
  )
  let extra = (:)
  for (k, v) in named {
    if k not in ("inset", "stroke", "fill") {
      extra.insert(k, v)
    }
  }
  let top_border = if use_default_stroke {
    (table.hline(y: 0, stroke: 1.2pt),)
  } else {
    ()
  }
  let bottom_border = if use_default_stroke {
    (table.hline(stroke: 1.2pt),)
  } else {
    ()
  }

  set text(size: font_size, weight: "regular")
  set par(leading: 0.7em, justify: false, first-line-indent: 0pt)
  show table.cell: it => {
    if it.y < header_rows {
      context {
        set text(font: _sans_fonts_state.get(), weight: "bold", ligatures: false)
        it
      }
    } else {
      it
    }
  }
  table(
    columns: columns,
    align: resolved_align,
    inset: inset,
    stroke: stroke,
    fill: fill,
    ..extra,
    ..top_border,
    ..pos_args,
    ..bottom_border,
  )
}
