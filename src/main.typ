#import "utils.typ": screenshot-placeholder

#set page(
  paper: "a4",
  margin: (x: 1.8cm, y: 1.5cm),
)
#set text(
  font: "New Computer Modern",
  size: 11pt,
)
#set heading(numbering: "1.")

#let title = "Gestione di un dataset di film mediante orchestrazione di una pipeline"
#let authors = [
  Federico Vita \
  Master in Data Engineering
]
#let date = datetime.today().display()

// Title block
#align(center, text(17pt, weight: "bold", title))
#v(0.5em)
#align(center, text(12pt, style: "italic", authors))
#v(0.5em)
#align(center, text(date))
#v(2em)

// Indice (Table of Contents)
#show outline.entry: it => {
  it
  v(12pt, weak: true)
}
#outline(title: "Indice dei Contenuti", indent: auto)
#v(2em)

#pagebreak()

// Two-column layout removed for better readability
// #show: rest => columns(2, rest)

