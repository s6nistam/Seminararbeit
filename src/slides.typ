#import "@preview/polylux:0.4.0"

#import "german-dates.typ": semester, weekday
#import "colors.typ": *
#import "todo.typ": todo, list-todos, todo-state, hide-todos
#import "elements.typ": *

#let uncover = polylux.uncover
#let only = polylux.uncover
#let later = polylux.later
#let slide(..args) = {
    state("grape-suite-slides", ()).update(k => {
        k.push("normal")
        k
    })

    polylux.slide(..args)
}

#let slide-columns(top-body, body-a, body-b, columns: (50%, 50%), ..args) = slide(..args)[
    #top-body

    #grid(columns: columns, body-a, body-b, ..args.pos())
]

#let focus-slide(body) = {
    set page(fill: fh-mint-150)
    set text(fill: white)

    state("grape-suite-slides", ()).update(k => {
        k.push("focus")
        k
    })

    polylux.slide[
        #show: align.with(center + horizon)
        #text(size: 1.5em, weight: "bold")[
            #v(-0.75em)
            #body
        ]
    ]
}

#let slides(
    title: none,
    subtitle: none,

    head-replacement: none,
    title-replacement: none,
    footer: none,

    author: none,
    email: none,

    page-numbering: (n, total) => {
        text(size: 0.75em, strong[#n.first()])
        text(size: 0.5em, [ \/ #total.first()])
    },

    show-title-slide: true,
    show-author: true,
    show-semester: true,
    show-date: true,
    show-outline: true,
    show-todolist: true,
    show-footer: true,
    show-page-numbers: true,

    outline-title-text: "Inhaltsverzeichnis",

    fontsize: 18pt,
    text-font: ("Atkinson Hyperlegible Next", "Atkinson Hyperlegible", "Libertinus Serif"),
    math-font: ("STIX Two Math", "New Computer Modern Math"),

    date: datetime.today(),
    date-format: (date) => if type(date) == type(datetime.today()) [#weekday(date.weekday()), #date.display("[day].[month].[year]")] else { date },

    body
) = {
    let left-footer = if footer != none {
        footer
    } else {
        text(size: 0.5em, (
            if show-semester [#semester(short: true, date)],
            [#title],
            if show-author { author }).filter(e => e != none).join[ --- ]
        )
    }

    show footnote.entry: set text(size: 0.5em)

    show heading: set text(fill: fh-mint-150)
    set heading(numbering: "1.")

    set text(size: fontsize, font: text-font)
    show math.equation: set text(font: math-font, size: fontsize)

    set page(paper: "presentation-16-9",
        footer: {
            let fs = state("grape-suite-slides", ())

            (context if show-footer and (not show-title-slide or here().page() > 1) {
                set text(fill: fh-mint-125)

                left-footer

                h(1fr)

                if show-page-numbers {
                    page-numbering(counter(page).at(here()), counter(page).final())
                }
            })
        }
    )

    show: sentence-logic

    if show-title-slide {
        slide(align(horizon, [
            #block(inset: (left: 1cm, top: 3cm))[
                #if head-replacement == none [
                    #text(fill: fh-mint-150, size: 2em, strong[#title ])\
                ] else { head-replacement }
                //
                #if title-replacement == none [
                   #text(fill: fh-mint-125, strong(subtitle))
                ] else { title-replacement }

                #set text(size: 0.75em)
                #if show-author [#author #if email != none [--- #email ] \ ]
                #if show-semester [#semester(date) \ ]
                #if show-date { date-format(date) }
            ]
        ]))
    }

    if show-outline {
        set page(fill: fh-white, footer: context if show-footer {
            set text(fill: fh-mint-125)

            left-footer
        })

        slide[
            #set text()
            #context {
                // let elems = query(selector(heading).after(here()))

                // enum(..elems
                //     .filter(e => e.level == 1 and e.outlined)
                //     .map(e => {
                //         e.body
                //     }))
                show outline.entry: it => link(
                it.element.location(),
                it.indented(text(fill: fh-mint-110)[#it.prefix()], [#text(fill: fh-mint-110)[#it.body()] #box(width: 1fr, it.fill) #it.page()]),
                )
                show outline.entry.where(
                level: 1
                ): set text(weight: "bold")
                outline(depth: 1)
            }
        ]
    }

    counter(page).update(1)

    set page(fill: white)
    body
}
