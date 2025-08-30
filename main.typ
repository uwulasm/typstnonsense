#set page(margin: 1.75in)
#set par(leading: 0.55em, spacing: 0.55em, first-line-indent: 1.8em, justify: true)
#set text(font: "New Computer Modern")
#set heading(numbering: "1.")
#show heading: set block(above: 1.4em, below: 1em)

#let vector2(x_in, y_in) = {
    (
        x: x_in,
        y: y_in,
    )
}

#let iterate(seed, f) = {
    (
        v: seed,
        next: () => {
            iterate(f(seed), f)
        },
        running: true,
    )
}

#let naturals() = iterate(0, x => x + 1)

#let take(length, iter, i: 0) = {
    let should_run = true

    if i >= length {
        should_run = false
    }

    (
        v: iter.v,
        next: () => {
            take(length, (iter.next)(), i: i + 1)
        },
        running: should_run,
    )
}

#let filter(cond, iter) = {
    let value = iter

    while not cond(value.v) {    
        value = (value.next)()
    }

    (
        v: value.v,
        next: () => {
            filter(cond, (value.next)())
        },
        running: true,
    )
}

#let repeat(x) = {
    iterate(x, x => x)
}

#let collect(iter) = {
    let output = ()
    let value = iter
    let i = 0
    while value.running and i < 25 {
        output.push(value.v)
        value = (value.next)()
        i += 1
    }

    if i == 25 {
        output.push("etc.")
    }

    output
}

#let conjoin(a, iter) = {
    (
        v: a,
        next: () => {
            (
                v: iter.v,
                next: () => {
                    (iter.next)()
                },
                running: iter.running,
            )
        },
        running: true,
    )
}

#let zip(a, b) = {
    (
        v: (a.v, b.v),
        next: () => {
            zip((a.next)(), (b.next)())
        },
        running: a.running and b.running,
    )
}

#let map(f, iter) = {
    (
        v: f(iter.v),
        next: () => {
            map(f, (iter.next)())
        },
        running: iter.running,
    )
}

#let take_while(cond, iter) = {
    let should_run = true

    if not cond(iter.v) {
        should_run = false
    }

    (
        v: iter.v,
        next: () => {
            take_while(cond, (iter.next)())
        },
        running: should_run,
    )
}

#let v2len(v) = { 
    calc.sqrt(v.x * v.x + v.y * v.y)
}

#let lazy(a) = {
    () => a
}

#{
    let v = vector2(1, 1)
    [#v \ ]
    [#v2len(v) \ ]
    [#((naturals().next)().next)() \ ]
    [#collect(take(5, iterate(1, x => x * 2))) \ ]
    [#collect(take(5, filter(x => calc.rem(x, 2) == 0, naturals()))) \ ]
    [#collect(take(10, naturals())) \ ]
    [#collect(take(5, conjoin(69, naturals()))) \ ]

    let first_row = conjoin(1, repeat(0))
    let next_row = row => map(((a, b)) => a + b, zip(row, conjoin(0, row)))
    let rows = iterate(first_row, next_row)
    let pascal = map(row => take_while(x => x != 0, row), rows)

    [#collect(map(x => collect(x), take(10, pascal)))]

    [\ ]
    for i in collect(take(20, naturals())) {
        [#i\ ]
    }
}
