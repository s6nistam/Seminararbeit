#import "/src/seminar-paper.typ"
#import "/src/slides.typ": *
#import "/src/german-dates.typ"
#import "/src/colors.typ" : *
#import "/src/todo.typ" : *
#import "@preview/drafting:0.2.2": margin-note as todo_side
#import "@preview/theorion:0.4.1": *
#import cosmos.rainbow: *
#import "@preview/subpar:0.2.1"
#import "@preview/zero:0.5.0": *

#let to-scientific = (x) => {
  let n = float(x)
  if n == 0 {
    "0e0"
  } else {
    let exp = calc.floor(calc.log(calc.abs(n)))
    let mant = n / calc.pow(10, exp)
    str(mant)+"e"+str(exp)
  }
}

#let to-sci(x) = {
  let s = str(x)
  let is_number = s.matches(regex("^[+-]?[0-9]*.?[0-9]+$"))

  if is_number.len() != 0  {
    to-scientific(s)
  } else {
    s
  }
}

#let convert-csv-to-sci(arr) = arr.map(row => row.map(cell => to-sci(cell)))

#let table5col(..conts) = {
  show table: format-table(none, auto, auto, auto, auto)
  table(
    columns: 5,
    align: center,
    $(N_t, N_x)$, $"Error"_"ODIL"$, $"Error"_"FD"$, $kappa_2 (J^T J)$, "CFL",
    ..conts
  )
}

#let table4col(..conts) = {
  show table: format-table(none, auto, auto, auto)
  table(
    columns: 4,
    align: center,
    $(N_t, N_x)$, $"Error"_"ODIL"$, $"Error"_"FD"$, "CFL",
    ..conts
  )
}

#let subfigure(contents, sub-delay: 0, ref-delay: 0, ..args) = {
  if ref-delay != 0 { context {
    let cur = counter(figure.where(kind: image)).get().first()
    counter(figure.where(kind: image)).update(cur + -1)
  }}
  subpar.grid(
    contents,
    numbering: n => numbering("1.1", counter(heading).get().first(), n),
    numbering-sub: (n, m) => {numbering("(a)", m+sub-delay)},
    numbering-sub-ref: (m, n) => numbering("1.1a", counter(heading).get().first(), m, n),
    ..args,
  )
}

#let crop(img, trim: (left: 0%, right: 0%, top: 0%, bottom: 0%)) = {
  box(
    img,
    clip: true,
    inset: trim,
  )
}

#let theorion-restate(filter: it => true, render: it => it.render, fill: none) = context {
	for el in query(<theorion-frame-metadata>) {
		let figure-el = query(selector(figure).before(el.location())).last()
		let get-loc = () => el.location()
		let it = el.value
		assert(type(it) == dictionary, message: "The metadata must be a dictionary.")
		it.get-loc = get-loc
		it.el = figure-el
		it.label = if figure-el.has("label") { figure-el.label } else { none }
		let filter = if type(filter) == label {
			it => it.label == filter
		} else {
			filter
		}
		if filter(it) {
			let prefix = (it.get-prefix)(get-loc, number: it.number, supplement: it.supplement)
			// Render using the same fill color as `theorem` (fh-mint).
      if fill != none {
        (render(it))(
          prefix: prefix,
          title: it.title,
          full-title: (it.get-full-title)(prefix, it.title),
          fill: fill,
          it.body
        )
      }
      else{
			(render(it))(
				prefix: prefix,
				title: it.title,
				full-title: (it.get-full-title)(prefix, it.title),
				it.body
			)
      }
		}
	}
}

// #let theorem = theorem.with(fill: purple)
// #let theorion-restate = theorion-restate.with(fill:purple)
// #let lemma = lemma.with(fill: lilac)
// #let definition = definition.with(fill: blue)
// #let korollar = corollary.with(fill: cyan)
// #let beispiel = theorem.with(supplement: "Beispiel", fill: navy)
// #let anmerkung = note-box

#let theorem = theorem.with(fill: fh-mint)
#let theorion-restate = theorion-restate.with(fill:fh-mint)
#let lemma = lemma.with(fill: fh-mint-110)
#let definition = definition.with(fill: fh-mint-125)
#let korollar = theorem.with(supplement: "Korollar", fill: fh-mint-150)
#let beispiel = theorem.with(supplement: "Beispiel", fill: fh-mint-175)
#let anmerkung = note-box.with(fill:fh-mint)


#let colorize(color, content) = {
  set text(color)
  content
}