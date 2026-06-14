// Helper per formattazione
#let note_box(content) = {
  block(
    fill: luma(250),
    stroke: (left: 3pt + rgb("#0078D4")), // Azure Blue
    inset: 12pt,
    width: 100%,
    radius: 4pt,
    content
  )
}

#let project_title = "Gestione di un dataset di film mediante orchestrazione di una pipeline"
#let author_name = "Federico Vita"
