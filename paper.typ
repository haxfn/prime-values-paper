// =====================================================================
//  Prime values of a strip-folding recursion
//  All tables and figures are reproduced by the ancillary script
//  vishal_prime.py (see Section 5).
// =====================================================================

#set document(title: "Prime values of a strip-folding recursion", author: "Vishal P")
#set page(paper: "a4", margin: (x: 2.6cm, y: 2.6cm), numbering: "1")
#set text(font: "New Computer Modern", size: 11pt, lang: "en")
#set par(justify: true, leading: 0.62em, spacing: 0.95em)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.5em, below: 0.9em)
#show heading.where(level: 1): set text(size: 13.5pt)
#show heading.where(level: 2): set text(size: 11.5pt)
#set math.equation(numbering: "(1)")
#set figure(gap: 0.9em)
#show figure.caption: set text(size: 9.5pt)
#show link: set text(fill: rgb("#1a4f9c"))
#show ref: it => {
  let el = it.element
  if el != none and el.func() == math.equation {
    link(el.location(), numbering("(1)", ..counter(math.equation).at(el.location())))
  } else { it }
}
#show bibliography: set heading(numbering: none)
#set table(stroke: (x, y) => if y == 0 { (bottom: 0.7pt) } else { none }, inset: (x: 7pt, y: 4pt))

// ---------- helpers ------------------------------------------------------
#let body-style(body) = text(style: "italic", body)
// One rule for the theorem-like kinds. In HTML (website) they become
// <div class="thm KIND">, styled by the site's typst-html CSS.
#let thm-show(name, italic) = it => context {
  if target() == "html" {
    html.elem("div", attrs: (class: "thm " + lower(name)))[*#name #it.counter.display(it.numbering).* #it.body]
  } else {
    block(above: 1.1em, below: 1.1em, width: 100%)[
      #set align(left)
      *#name #it.counter.display(it.numbering).* #if italic { body-style(it.body) } else { it.body }
    ]
  }
}
#show figure.where(kind: "proposition"): thm-show("Proposition", true)
#show figure.where(kind: "remark"): thm-show("Remark", false)
#show figure.where(kind: "example"): thm-show("Example", false)
#let proposition(body) = figure(body, kind: "proposition", supplement: [Proposition], numbering: "1", outlined: false)
#let remark(body) = figure(body, kind: "remark", supplement: [Remark], numbering: "1", outlined: false)
#let example(body) = figure(body, kind: "example", supplement: [Example], numbering: "1", outlined: false)
#let proof(body) = context {
  set math.equation(numbering: none)
  if target() == "html" {
    html.elem("div", attrs: (class: "proof"))[_Proof._ #body #html.elem("span", attrs: (class: "qed"))[□]]
  } else {
    block(above: 0.8em, below: 1.1em, width: 100%)[_Proof._ #body #h(1fr) $square$]
  }
}

// ---------- HTML export (website) ----------------------------------------
// Only active when target() == "html"; the PDF is unaffected.
#show math.equation.where(block: true): it => context {
  if target() == "html" and it.numbering != none {
    html.elem("div", attrs: (class: "equation"), {
      it
      html.elem("span", attrs: (class: "eq-number"), counter(math.equation).display(it.numbering))
    })
  } else { it }
}
// Drawn layout (the strip diagrams) has no HTML equivalent: embed it as SVG.
#let web-frame(body) = context if target() == "html" { html.frame(body) } else { body }

// strip diagram: markers A (blue) and B (orange) on a strip of length 2
#let strip(a, b) = {
  let u = 5.2cm
  let x0 = 0.5cm
  box(width: 2 * u + 1cm, height: 1.7cm)[
    #place(top + left, dx: x0, dy: 1.0cm, line(length: 2 * u, stroke: 0.9pt))
    #for t in (0, 1, 2) {
      place(top + left, dx: x0 + t * u, dy: 0.9cm, line(angle: 90deg, length: 0.2cm, stroke: 0.6pt))
      place(top + left, dx: x0 + t * u - 0.25cm, dy: 1.32cm, box(width: 0.5cm, align(center, text(size: 8pt)[#t])))
    }
    #place(top + left, dx: x0 + a * u - 2.6pt, dy: 1.0cm - 2.6pt, circle(radius: 2.6pt, fill: rgb("#1f77b4"), stroke: none))
    #place(top + left, dx: x0 + a * u - 0.15cm, dy: 0.42cm, text(size: 9pt, fill: rgb("#1f77b4"))[$A$])
    #place(top + left, dx: x0 + b * u - 2.6pt, dy: 1.0cm - 2.6pt, circle(radius: 2.6pt, fill: rgb("#ff7f0e"), stroke: none))
    #place(top + left, dx: x0 + b * u - 0.15cm, dy: 0.42cm, text(size: 9pt, fill: rgb("#d35400"))[$B$])
  ]
}

// ---------- title and abstract ------------------------------------------------
// In HTML the page title and author come from the website page.
#let abstract = [
  *Abstract.* A strip of length two is folded repeatedly, the part up to a marker $A$ by a factor $q$ and the part between $A$ and a second marker $B$ by a factor $p$. After $n$ folds the position of $B$ is $V(n) slash (p q)^n$, where $V(n) = 2 q^n + (q^n - p^n) slash (q - p)$; for $(p,q) = (2,3)$ this is $3^(n+1) - 2^n$, and $V(n)$ is prime for many $n$. We show that the construction iterates the affine map $x |-> (q x + 1) slash p$, which for $(p,q) = (2,3)$ is the Collatz map without its parity condition, and extend it to $m$ markers; in a numerical scan the heuristic prime yield decreases as $m$ grows. We determine when a single prime divides every $V(n)$ and give a family of pairs $(p,q)$ for which two primes cover all $n$. A Bateman--Horn-type heuristic for the frequency of prime values is checked against the OEIS data for $(2,3)$ up to $n = 2 dot 10^5$ and against $94$ further pairs, and we discuss two of its limitations: correlations between the local factors, and algebraic factorisations. Finally, a Fermat-type congruence explains the dense strips in scatter plots of $V(n)$ modulo $n$ and yields infinitely many pseudoprimes for every pair $(p,q)$.

  #v(0.3em)
  _Mathematics Subject Classification (2020):_ 11A41, 11B37, 11Y11.
]

#context if target() == "html" {
  html.elem("div", attrs: (class: "abstract"), abstract)
} else [
  #align(center)[
    #text(size: 17pt, weight: "bold")[Prime values of a strip-folding recursion]
    #v(0.5em)
    #v(1.1em)
    #text(size: 12pt)[Vishal P] \
    #v(0.2em)
    #text(size: 10pt)[#link("mailto:313vishalp@gmail.com")[`313vishalp@gmail.com`]]
  ]

  #v(0.8em)
  #align(center)[
    #block(width: 90%)[
      #set text(size: 10pt)
      #set par(justify: true)
      #align(left, abstract)
    ]
  ]
]

// ---------- Introduction ----------------------------------------------------
#heading(numbering: none)[Introduction]

Primes occur in many contexts, and the regularities of their distribution are only partly understood. This paper reports an experiment, begun by the author in 2016, that started with the repeated folding of a strip: the numerators of the resulting positions are prime for a surprisingly large set of fold counts. The construction leads to several questions that can be answered precisely and to some that cannot.

The numerators turn out to be classical objects. They form a binary linear recurrence with characteristic roots $p$ and $q$, and for $(p,q) = (2,3)$ they are the numbers $3^(n+1) - 2^n$, whose prime values have been listed in the OEIS since 2004 @oeis. The tools we use are standard: local densities and Bateman--Horn-type heuristics for prime values of exponential sequences @bateman1962 @wagstaff1983, covering sets in the manner of Sierpiński @sierpinski1960, and Fermat-type congruences for linear recurrences @everest2003. What the folding construction contributes is a natural two-parameter family $V(n; p, q)$ and a set of concrete questions about it; the results are elementary, and the main contribution is the experimental comparison with the heuristic.

The main results are the following.

+ *Structure* (Section 2). The numerators $V(n)$ satisfy $V(n) = q V(n-1) + p^(n-1)$ and have a closed form (Proposition 1). The construction is the iteration of the affine map $x |-> (q x + 1) slash p$ from the starting value $2$, which for $(p,q) = (2,3)$ is the shortcut Collatz map $x |-> (3x+1) slash 2$ applied without its parity condition (Proposition 2). With $m$ markers the numerators satisfy a linear recurrence of order $m$ and the factors must be pairwise coprime (Proposition 3); in a numerical scan the heuristic prime yield falls as $m$ grows (Section 2.3).
+ *Obstructions* (Section 3.2). For coprime $p, q$, a single prime divides all $V(n)$ exactly when it divides both $p$ and $2q + 1$ (Proposition 4). A family of pairs is covered by the two primes $2$ and $ell$ (Proposition 5).
+ *Frequency* (Sections 3.1, 3.3, 3.4). The number of prime values grows logarithmically, as a Bateman--Horn-type heuristic predicts. The prediction is compared with the OEIS data for $(2,3)$ up to $n = 2 dot 10^5$ and with a survey of ninety-four further pairs. Among the pairs with $p, q <= 16$ and the original starting positions, $(2,3)$ has the largest heuristic growth coefficient. We also point out where the heuristic in its simplest form is inaccurate.
+ *Remainders* (Section 4). A Fermat-type congruence (Proposition 7) explains the dense horizontal strips in the scatter plot of $V(n) mod n$, and yields infinitely many pseudoprimes for every pair (Proposition 8).

Section 1 describes the construction and the questions it raises. Sections 2 to 4 are organised as above; Section 5 describes the code and Section 6 collects open questions. The code and data are also available at https://github.com/haxfn/prime-values-paper.

// ---------- 1 ----------------------------------------------------------------
= The construction <sec-origin>

Consider a strip two units long, folded at the middle. Let $A$ be the marker at position $1$ and $B$ the marker at the far end, position $2$ (top row of @fig-strips). Now fold the part of the strip from the origin to $A$ to a third of its length, and the part from $A$ to $B$ to half. The marker $A$ moves to $1 slash 3$, and $B$ moves to
$ B = (A + 2)/2 = (1/3 + 2)/2 = 7/6. $
Repeating the process, $A$ moves to $1 slash 9$ and $B$ to $(1 slash 9 + 7 slash 6) slash 2 = 23 slash 36$; then to $1 slash 27$ and $73 slash 216$; and so on (@fig-strips and @tab-folds).

#figure(
  web-frame(grid(
    columns: (2.6cm, auto), row-gutter: 0.2cm, align: (left + horizon, left),
    text(size: 9pt)[start], strip(1, 2),
    text(size: 9pt)[after 1 fold], strip(1/3, 7/6),
    text(size: 9pt)[after 2 folds], strip(1/9, 23/36),
  )),
  caption: [The markers $A$ and $B$ on the strip of length $2$ at the start and after one and two folds, with folding factors $3$ (origin to $A$) and $2$ ($A$ to $B$).],
) <fig-strips>

#figure(
  table(
    columns: 4, align: (center + horizon, center + horizon, center + horizon, center + horizon), inset: (x: 9pt, y: 8pt),
    table.header[*Folds $n$*][*Position of $A$*][*Position of $B$*][*Numerator*],
    $1$, $display(1/3)$, $display(7/6)$, $7$,
    $2$, $display(1/9)$, $display(23/36)$, $23$,
    $3$, $display(1/27)$, $display(73/216)$, $73$,
    $4$, $display(1/81)$, $display(227/1296)$, $227$,
    $dots.v$, $dots.v$, $dots.v$, $dots.v$,
    $11$, $display(1/3^11)$, $display(529393/6^11)$, $529393$,
  ),
  caption: [Positions of the markers after $n$ folds.],
) <tab-folds>

The position of $B$ is a fraction whose denominator is $(2 dot 3)^n$, where $n$ is the number of folds, and the numerators are prime: $7$, $23$, $73$, $227$, and even the eleventh, $529393$.

The primality does not persist: the next numerators are $697 = 17 dot 41$, $2123 = 11 dot 193$ and $6433 = 7 dot 919$, all composite. But primes return at $n = 8, 9, 10, 11$ and $15$ and again later (Section 3), and considerably more often than among random numbers of the same size (Section 3.3).

The construction raises three questions: why a third for the origin-to-$A$ part and a half for the rest, why not the other way around, and why these two factors rather than, say, a third and a fifth. They are addressed in Sections 2.1, 2.2 and 3.4.

// ---------- 2 ----------------------------------------------------------------
= Simplification and generalisation <sec-general>

== The recursion and its closed form <sec-closed>

Let $q$ be the folding factor of the strip from the origin to $A$, and $p$ the folding factor of the strip from $A$ to $B$. The number of markers is two throughout this section; Section 2.3 treats $m$ markers.

Write $A_n$ and $B_n$ for the positions after $n$ folds. As in the example, $A_n = q^(-n)$, the strip has length $B_0 = 2$ to begin with, and the new position of $B$ is obtained from the old one by
$ B_0 = 2, quad A_n = q^(-n), quad B_n = (A_n + B_(n-1))/p quad (n >= 1). $ <eq-rule>
Iterating gives the nested expressions
$ B_1 = (1/q + 2)/p, quad B_2 = ((1/q + 2)/p + 1/q^2)/p, quad B_3 = (((1/q + 2)/p + 1/q^2)/p + 1/q^3)/p, quad dots $
and since only the numerator of $B_n$ matters, we define $V(n) = (p q)^n B_n$. (For $(p,q) = (2,3)$ this is the numerator of the fractions in @tab-folds, whose denominator is $6^n$.)

#proposition[
  Let $p != q$ be integers. Then $V(n) = (p q)^n B_n$ is an integer for every $n >= 0$, and
  $ V(0) = 2, quad V(n) = q V(n-1) + p^(n-1) quad (n >= 1). $ <eq-rec>
  Consequently
  $ V(n) = 2 q^n + q^(n-1) + q^(n-2) p + dots.c + q p^(n-2) + p^(n-1) = 2 q^n + (q^n - p^n)/(q - p). $ <eq-closed>
] <prop-closed>

#proof[
  Multiplying the rule @eq-rule by $(p q)^n$,
  $ V(n) = (p q)^n (q^(-n) + B_(n-1))/p = p^(n-1) + q (p q)^(n-1) B_(n-1) = p^(n-1) + q V(n-1). $
  Since $V(0) = B_0 = 2$, induction shows that every $V(n)$ is an integer. Unrolling the recursion gives $V(n) = 2 q^n + sum_(j=0)^(n-1) q^(n-1-j) p^j$, the first expression in @eq-closed; for $p != q$ the sum is the geometric sum $(q^n - p^n)/(q - p)$.
]

The first expression in @eq-closed is what one obtains by expanding the nested fractions directly; the recursion @eq-rec avoids that expansion.

#remark[
  _Special cases and checks._ For the original inputs $(p,q) = (2,3)$ we get $V(1) = 2 dot 3 + 1 = 7$, $V(2) = 2 dot 3^2 + 3 + 2 = 23$ and $V(3) = 2 dot 3^3 + 3^2 + 3 dot 2 + 2^2 = 73$, in agreement with @tab-folds. Moreover @eq-closed collapses to
  $ V(n) = 3^(n+1) - 2^n quad ((p,q) = (2,3)), $ <eq-23>
  so for instance $V(11) = 3^12 - 2^11 = 531441 - 2048 = 529393$. The numbers in @tab-folds are therefore numbers of the form $3^(n+1) - 2^n$, relatives of the Mersenne-type numbers.
]

#remark[
  _The other order._ The roles of $p$ and $q$ are not symmetric. For $(p,q) = (3,2)$, that is, a half for the origin-to-$A$ part and a third for the rest, @eq-closed gives the classical sequence $V(n) = 2^n + 3^n$. So the other order is a genuinely different function, and it is a much poorer one for finding primes (Section 3.4).
]

#remark[
  _A binary recurrence._ Eliminating the term $p^(n-1)$ between @eq-rec for $n$ and $n-1$ gives $V(n) = (p + q) V(n-1) - p q V(n-2)$ for $n >= 2$, with $V(0) = 2$ and $V(1) = 2q + 1$. Thus $V$ is a second-order linear recurrence sequence with characteristic roots $p$ and $q$. For $(2,3)$: $V(n) = 5 V(n-1) - 6 V(n-2)$, for example $5 dot 23 - 6 dot 7 = 73$.
]

== The Collatz map and the OEIS <sec-collatz>

#proposition[
  Let $T(x) = (q x + 1)/p$. Then $q^n B_n = T^(n)(2)$ for all $n >= 0$, and hence $V(n) = p^n T^(n)(2)$.
] <prop-collatz>

#proof[
  Put $x_n = q^n B_n$. Then $x_0 = 2$, and by the rule @eq-rule, $x_n = q^n (q^(-n) + B_(n-1))/p = (1 + q x_(n-1))/p = T(x_(n-1))$. Finally $V(n) = (p q)^n B_n = p^n x_n$.
]

So the folding construction is nothing but the iteration of an affine map from the starting value $2$: the fractions $B_n$ are the iterates divided by $q^n$.

#remark[
  _The $3 x + 1$ problem and the OEIS._ For $(p,q) = (2,3)$ the map $T$ is the usual shortcut form $x |-> (3x + 1)/2$ of the Collatz map, and @prop-collatz says that $V(n) slash 2^n$ are its iterates started, formally and without any parity condition, at $x = 2$: $7/2, 23/4, 73/8, 227/16, dots$. Since $T(x) + 1 = (3/2)(x + 1)$, this gives again $T^(n)(2) = 3 (3/2)^n - 1$ and $V(n) = 3^(n+1) - 2^n$. The connection with the $3 x + 1$ problem @lagarias1985 should not be overstated: the difficulty of that problem lies in the choice between $x slash 2$ and $(3 x + 1) slash 2$ according to parity, and here only one branch is ever applied, so the iteration is an elementary affine recursion. It does mean that the original choice of a third and a half uses the same constants as the Collatz map, and for general $(p,q)$ the map $T$ is one branch of the maps considered in generalised $3 x + 1$ problems.

  The sequence is also classical in another way. The numbers $V(n)$ for $(2,3)$ are listed in the OEIS @oeis as A083313 (where $V(n)$ is the term of index $n + 1$) and as A064686 (index $n + 2$); the entry A083313 records, among other interpretations, a count of skinny Boolean functions that are also Horn functions. The values of $n$ for which $V(n)$ is prime form the sequence A095906 (with $k = n + 1$). Its $46$ terms run up to $k = 181378$, and a comment by R. Price (2016) in that entry records that the next term exceeds $2 dot 10^5$; the large terms are probable primes. What the folding construction adds is the two-parameter family $V(n; p, q)$ and the questions it suggests.
]

== More place-holders <sec-m>

We now consider $m$ markers. The following is the most natural generalisation, and it contains the case $m = 2$.

Let $f_1, dots, f_m >= 2$ be integers and let $x_1 (0), dots, x_m (0)$ be integers (the positions of the $m$ markers at the start; the case $m = 2$ above has $x(0) = (1, 2)$). One fold replaces the positions by
$ x^prime_i = (x^prime_(i-1) + x_i)/f_i quad (i = 1, dots, m), quad x^prime_0 = 0. $ <eq-m>
For $m = 2$ and $(f_1, f_2) = (q, p)$ this reads $A' = A slash q$ and $B' = (A' + B) slash p$, which is the rule @eq-rule. Put $D = f_1 dots.c f_m$ and $V_m (n) = D^n x_m (n)$.

#proposition[
  + The numbers $V_m (n)$ are integers and satisfy a linear recurrence of order $m$ whose characteristic roots are $D slash f_1, dots, D slash f_m$. If the $f_i$ are pairwise distinct, then $V_m (n) = sum_(i=1)^m c_i (D slash f_i)^n$ for constants $c_i$ depending on $x(0)$.
  + If a prime $ell$ divides two of the $f_i$, then $ell divides V_m (n)$ for all $n >= m$.
] <prop-m>

#proof[
  By @eq-m, $x(n) = M x(n-1)$ for the lower triangular matrix $M$ with entries $M_(i j) = 1 slash (f_j f_(j+1) dots.c f_i)$ for $j <= i$ and diagonal $1 slash f_i$. The matrix $A = D M$ has integer entries $D slash (f_j dots.c f_i)$ and diagonal entries $D slash f_i$, and $V_m (n) = e_m^T A^n x(0)$. This is an integer, and by the Cayley--Hamilton theorem it satisfies the recurrence with the characteristic polynomial of $A$, namely $product_i (t - D slash f_i)$. If the roots are distinct the solution has the stated form.

  (2) If $ell$ divides two of the factors, then $ell$ divides $D slash f_i$ for every $i$, so all diagonal entries of $A$ vanish modulo $ell$. Then $A$ is nilpotent modulo $ell$, $A^m equiv 0$, and $V_m (n) = e_m^T A^n x(0) equiv 0 (mod ell)$ for $n >= m$.
]

For $m = 2$ the roots are $D slash f_1 = p$ and $D slash f_2 = q$, in agreement with the binary recurrence of Section 2.1, and part (2) contains the common-factor case of @prop-bad. For $m >= 3$ part (2) means that the factors must be _pairwise_ coprime, not merely coprime as a set, if there is to be any hope of primes.

#remark[
  _One surviving term._ From the integer recursion $X_i (n) = f_i^(n-1) X_(i-1)(n) + (f_1 dots.c f_(i-1)) X_i (n-1)$ for $X_i (n) = (f_1 dots.c f_i)^n x_i (n)$, one finds $V_m (n) equiv x_1 (0) (f_2 dots.c f_m)^(n-1) (mod f_1)$ for $n >= 1$. For $m = 2$ this is $V(n) equiv p^(n-1) (mod q)$: modulo a divisor of $q$ only the folding factor of $B$ survives. For any $m$ a single term remains modulo $f_1$.
]

How does the prime yield change with $m$? The numbers $V_m (n)$ grow like $b^n$ with $b = max_i D slash f_i = D slash min_i f_i$, up to a polynomial factor. By the heuristic of Section 3.3 below, $V_m (n)$ is then prime with probability about $C slash (n ln b)$, where $C$ is the sieve constant of the sequence, and the expected number of primes up to $N$ grows like $kappa ln N$ with the _growth coefficient_ $kappa = C slash ln b$. By @prop-m(2) the factors must be pairwise coprime, and for pairwise coprime $f_i >= 2$ the base $b$ is smallest at the first $m$ primes, where it equals $(2 dot 3 dots.c p_m) slash 2$, that is $b = 3, 15, 105$ for $m = 2, 3, 4$. The sieve constant, on the other hand, grows only slowly: when it is computed from the primes $ell <= L$, it cannot exceed $product_(ell <= L) (1 - 1 slash ell)^(-1) approx e^gamma ln L$, which is $7.5$ for $L = 60$, and the largest values found are $6.5$ to $7.4$. This bound does not apply to the full infinite product, so the following is an experimental observation rather than a theorem: in the range scanned, the sieve constant does not compensate for the growth of $b$.

We tested this in a scan of all pairwise coprime sets of distinct factors $f_i in {2, dots, 20}$ ($f_i in {2, dots, 14}$ for $m = 4$), with starting positions $x_i (0) in {1, dots, 4}$ (twelve random starting positions in ${1, dots, 5}$ for $m = 4$), computing $C$ from the primes $ell <= 60$ ($ell <= 40$ for $m = 4$).

#figure(
  table(
    columns: 6, align: (center, center, center, center, center, center),
    table.header[*$m$*][*parameter sets*][*with $C = 0$*][*smallest base $b$*][*largest $C$*][*best $kappa = C slash ln b$*],
    $2$, $3456$, $58 %$, $3$, $6.48$, $4.10$,
    $3$, $114048$, $62 %$, $15$, $7.35$, $2.40$,
    $4$, $22752$, $67 %$, $105$, $6.72$, $1.34$,
  ),
  caption: [Prime yield for $m = 2, 3, 4$ markers over pairwise coprime factor sets and starting positions (see text). "$C = 0$" means that some prime $ell <= 60$ ($ell <= 40$ for $m = 4$) divides all $V_m (n)$ from some point on. The best coefficient is attained for $m = 2$ at $f = (3,2)$, $x(0) = (2,3)$, for $m = 3$ at $f = (3,5,2)$, $x(0) = (4,3,4)$ and for $m = 4$ at $f = (5,2,3,7)$, $x(0) = (2,5,1,3)$. The values of $C$ use only the primes up to $60$ and are therefore smaller than converged constants: for the original pair $(2,3)$ with $x(0) = (1,2)$ one finds $4.12$ here and $4.74$ with the primes up to $5000$ in Section 3.3.],
) <tab-m>

The prediction agrees with the actual counts to within the expected fluctuations. For the four sets with the largest $kappa$ for $m = 3$, the numbers of primes found for $1 <= n <= 300$ are $14, 15, 7, 14$, against $13.3, 13.3, 13.0, 14.2$ predicted; for $m = 2$ they are $14, 18, 30, 18$ against $20.9, 21.4, 23.2, 20.1$. So, in the range scanned, more markers do not raise the heuristic prime yield but lower it: the best growth coefficient falls from $4.10$ to $2.40$ and $1.34$, because the base $b$ grows much faster than the sieve constant. (The constants are truncated, at $ell <= 60$ for $m <= 3$ and $ell <= 40$ for $m = 4$, so the three values are not strictly comparable; the gaps between them are, however, larger than the effect of the truncation, which is about $15 %$ for the original pair.) Incidentally, the starting positions $x(0) = (1,2)$ of the original construction are not optimal: for $(f_1, f_2) = (3,2)$ the positions $(2,3)$, for which $V(n) = 5 dot 3^n - 2^(n+1)$, give $kappa = 4.10$ against $3.75$, and Section 3.3 confirms this with a more careful sieve.

// ---------- 3 ----------------------------------------------------------------
= The frequency of prime values <sec-freq>

The experiments below were done in Python. Primality is tested with the probable-prime routine of the GMP library with 25 repetitions, which includes Miller--Rabin tests @miller1976 @rabin1980. Write
$ pi_V (N) = hash {0 <= n <= N : V(n) "is prime"} $
for the number of prime values among the first folds, and $pi(N)$ for the usual prime counting function.

== Counting prime values <sec-count>

@fig-counts23 shows $pi_V (N)$ for $(p,q) = (2,3)$ against $pi(N)$, and @fig-counts-other shows two other pairs. The horizontal axis is the number $n$ of folds, and the counting function steps up whenever $V(n)$ is prime. The function increases very quickly at first, then its rate of increase decreases rapidly. We searched $n <= 7254$ and found that $V(n)$ is prime exactly for
$ n in {&0, 1, 2, 3, 4, 8, 9, 10, 11, 15, 28, 33, 40, 60, 72, 185, 190, 240, \
  &281, 1074, 1403, 1990, 2115, 3398, 3934, 4923, 5352}, $ <eq-list>
that is, $27$ values including $n = 0$ (where $V(0) = 2$). For $n <= 350$ the Miller--Rabin result agrees with an independent Baillie--PSW test. Moreover, Miller's test @miller1976 with all prime bases $a <= 2 (ln V(n))^2$ finds no witness for any of the $22$ values with $1 <= n <= 2115$ in this list. By Bach's bound @bach1990 this proves that these $V(n)$ are prime, assuming the generalised Riemann hypothesis for Dirichlet $L$-functions, for which a computer-verified proof was announced in November 2026 @leanrh2026. (Prime bases suffice: for composite $N$ the strong liars lie in a proper subgroup of $(ZZ slash N ZZ)^times$, and the least positive integer outside a subgroup is prime or has a factor in common with $N$.) The four values with $n = 3398, 3934, 4923, 5352$, up to $2554$ digits, are probable primes. This list agrees with the OEIS sequence A095906 @oeis (index $k = n + 1$), which continues with $n = 7659, 8644, 11831, 16028, dots$ up to $n = 181377$; according to a comment in that entry the search has been carried to $k = 2 dot 10^5$, giving altogether $46$ values of $n$ with $k <= 2 dot 10^5$. We use these terms, which are also probable primes, for the larger values of $N$ below.

#figure(
  image("figs/fig_counts_23.svg", width: 100%),
  caption: [$(p,q) = (2,3)$. Left: $pi_V (N)$ (orange) against $pi(N)$ (blue) for $N <= 350$, with the heuristic prediction of Section 3.3 (dashed). Right: $pi_V (N)$ and the prediction for $N <= 2 dot 10^5$ on a logarithmic axis; terms with $n > 7254$ are taken from OEIS A095906.],
) <fig-counts23>

#figure(
  image("figs/fig_counts_other.svg", width: 100%),
  caption: [Left: $(p,q) = (2,5)$ with $N <= 350$. Right: $(p,q) = (5,2)$ with $N <= 100$; by Proposition 4 the only primes are $V(0) = 2$ and $V(1) = 5$. Colours and the dashed heuristic curve as in @fig-counts23.],
) <fig-counts-other>

== Divisibility obstructions <sec-div>

Parameters with a common factor are hopeless, and this can be made precise; composite parameters without a common factor are not (Section 3.4).

#proposition[
  Let $p, q >= 2$ be integers.
  + If an integer $d >= 2$ divides both $p$ and $q$, then $d^(n-1) divides V(n)$ for all $n >= 1$. In particular $V(n)$ is composite for every $n >= 2$.
  + Let $p, q$ be coprime and $ell$ a prime. Then $ell divides V(n)$ for all sufficiently large $n$ if and only if $ell divides p$ and $ell divides 2q + 1$; in that case $ell divides V(n)$ for all $n >= 1$, and $V(n)$ is composite for every $n >= 2$.
] <prop-bad>

#proof[
  (1) Each term $q^(n-1-j) p^j$ in the first expression of @eq-closed is a product of $n - 1$ factors from ${p, q}$, hence divisible by $d^(n-1)$, and $2 q^n$ is divisible by $d^n$. For $n >= 2$ this gives $d divides V(n)$, and $V(n) >= 2 q^n > d$.

  (2) Suppose $ell divides p$ and $ell divides 2q + 1$. Then $ell divides V(1) = 2q + 1$, and for $n >= 2$ both terms of $V(n) = q V(n-1) + p^(n-1)$ are divisible by $ell$; also $V(n) >= V(2) > p >= ell$.

  Conversely, let $ell$ divide $V(n)$ for all large $n$. If $ell divides q$ then $ell tack.r.not p$ and $V(n) equiv p^(n-1) tack.r.not 0 (mod ell)$ by @eq-rec. If $ell divides p$ and $ell tack.r.not q$, then $V(n) equiv q V(n-1) (mod ell)$ for $n >= 2$, so $V(n) equiv q^(n-1) (2q + 1)$, which vanishes only if $ell divides 2q + 1$. If $ell divides q - p$ but not $p q$, then $(q^n - p^n)/(q-p) equiv n q^(n-1) (mod ell)$, so $V(n) equiv q^(n-1) (2q + n)$, which is nonzero for $n equiv.not -2q (mod ell)$. Finally, if $ell tack.r.not p q (q - p)$, write $V(n) equiv alpha q^n - beta p^n$ with $beta = (q - p)^(-1) tack.r.not 0$; if $V(m) equiv V(m+1) equiv 0$, then $q alpha q^m equiv q beta p^m$ and $alpha q^(m+1) equiv beta p^(m+1)$, whence $beta p^m (q - p) equiv 0$, a contradiction.
]

For example $(p,q) = (5,2)$ has $5 divides 2 dot 2 + 1$, and indeed $V(1), V(2), V(3), dots = 5, 15, 55, 235, 1095, dots$ are all multiples of $5$; similarly $(7,3)$, $(9,4)$ and $(6,7)$ (with $ell = 3$). These parameters are useless for finding primes.

Several primes can also cooperate, in the manner of Sierpiński and Riesel numbers: no single prime divides every $V(n)$, but two primes together divide all of them.

#proposition[
  Let $p, q >= 3$ be odd integers and $ell$ an odd prime with $2 p equiv 1$ and $2 q equiv -1 (mod ell)$. Then $2 divides V(n)$ for every even $n$ and $ell divides V(n)$ for every odd $n$. Consequently $V(n)$ is composite for every $n >= 2$.
] <prop-cover>

#proof[
  Since $p, q$ are odd, $V(n) = 2 q^n + sum_j q^(n-1-j) p^j equiv n (mod 2)$. Now $p equiv -q (mod ell)$ and $q - p equiv 2q equiv -1 tack.r.not 0 (mod ell)$, so for odd $n$,
  $ V(n) equiv 2 q^n + (q^n - (-q)^n)/(2q) = 2 q^n + q^(n-1) = q^(n-1) (2q + 1) equiv 0 (mod ell). $
  For $n >= 2$ we have $V(n) > 2q + 1 >= ell$, and $V(n) > 2$.
]

#example[
  The pairs $(5,13)$, $(11,7)$, $(11,13)$ (with $ell = 3$), $(11,3)$ (with $ell = 7$) and $(13,7)$ (with $ell = 5$) satisfy the hypotheses of @prop-cover. Their only prime values are $V(0) = 2$ and, for $(11,3)$, $V(1) = 7$ (here $V(1) = ell$). Among all pairs with $2 <= p, q <= 16$ these are exactly the coprime pairs not covered by @prop-bad that the family produces; a computer search for covering sets among the pairs of Section 3.4 with at most six prime values found no others.
]

For the original pair $(2,3)$ the situation is much better, because several small primes never divide $V(n) = 3^(n+1) - 2^n$.

#proposition[
  Let $(p,q) = (2,3)$ and $n >= 1$. Then $V(n)$ is odd and is divisible neither by $3$ nor by $5$. The other small primes $ell <= 31$ behave as in @tab-sieve.
] <prop-sieve>

#proof[
  $V(n) = 3^(n+1) - 2^n$ is odd for $n >= 1$, and $V(n) equiv -2^n eq.not 0 (mod 3)$. Modulo $5$, $V(n) equiv 0$ would mean $3 equiv (2 dot 3^(-1))^n = 4^n$, but $4^n in {1, 4}$ modulo $5$. Modulo $7$ the same computation gives $3 equiv 3^n$, that is, $n equiv 1 (mod 6)$, because $3$ is a primitive root modulo $7$. For the remaining entries of @tab-sieve we computed $V(n) mod ell$ over one full period of the (eventually periodic) sequence.
]

#figure(
  table(
    columns: 3, align: (center, left, left),
    table.header[*Prime $ell$*][*$ell divides V(n)$ exactly when*][*Period of $V(n) mod ell$*],
    $2, 3, 5, 13, 19, 29$, [never (for $n >= 1$)], [---],
    $7$, $n equiv 1 (mod 6)$, $6$,
    $11$, $n equiv 6 (mod 10)$, $10$,
    $17$, $n equiv 5 (mod 16)$, $16$,
    $23$, $n equiv 2 (mod 11)$, $11$,
    $31$, $n equiv 17 (mod 30)$, $30$,
  ),
  caption: [Small primes dividing $V(n) = 3^(n+1) - 2^n$ (verified for $n < 800$ by direct computation). For $ell = 7$ and $n = 1$ the divisor is $V(1) = 7$ itself.],
) <tab-sieve>

So $V(n)$, for $(p,q) = (2,3)$, is automatically "pre-sieved": it cannot be divisible by $2$, $3$ or $5$ (nor by $13, 19, 29$), which makes primes more likely than among random numbers of the same size. This is the structural reason for the high early hit rate seen in the figures.

== A heuristic for the frequency <sec-heur>

The graphs show that the rate of increase of $pi_V (N)$ drops rapidly. A quantitative explanation is the following. The numbers $V(n)$ grow exponentially, $V(n) approx 3^(n+1)$ for $(2,3)$, so their number of digits grows only linearly in $n$; a number of size $x$ is prime with probability about $1 slash ln x$ by the usual prime number heuristic, which here decays like $1 slash n$, and $sum 1 slash n$ grows only logarithmically. This is the kind of reasoning that Wagstaff applied to Mersenne numbers @wagstaff1983, and it is of Bateman--Horn type @bateman1962. Taking the small-prime structure of @prop-sieve into account:

*Heuristic.* Let $delta_ell$ be the long-run proportion of $n$ for which $ell divides V(n)$, and
$ C_(p,q) = product_ell (1 - delta_ell)/(1 - 1 slash ell). $
Then $V(n)$ should be prime with probability about $C_(p,q) slash ln V(n)$, and
$ E[pi_V (N)] approx 1 + C_(p,q) sum_(n=1)^N 1/(ln V(n)) approx (C_(p,q))/(ln max(p,q)) ln N + "const." $

Computing $delta_ell$ exactly from the periodic residues for all primes $ell <= 5000$ gives $C_(2,3) = 4.74$ (extending to $ell <= 20000$ changes this by less than $0.01$; we have not proved that the infinite product converges). For coprime $p, q$, @prop-bad shows that the factor for $ell$ vanishes exactly when $ell$ divides both $p$ and $2q + 1$, so that $C_(p,q) = 0$ in that case. @tab-heur compares the prediction with the data.

#remark[
  _Two limitations of the heuristic._ (a) _Correlations._ The product $C_(p,q)$ treats the events $ell divides V(n)$ for different $ell$ as independent. They are not, because all of them depend on $n$ through residues modulo the periods: for $(2,3)$, $7 divides V(n)$ exactly when $n equiv 1 (mod 6)$ and $31 divides V(n)$ exactly when $n equiv 17 (mod 30)$, so the two never occur together. A more faithful constant is obtained by sieving directly: the proportion of $n <= 2 dot 10^5$ for which $V(n)$ has no prime factor $ell <= 300$, multiplied by $product_(ell <= 300) (1 - 1 slash ell)^(-1)$. For $(2,3)$ this gives $4.25$, against $4.56$ for the product truncated at the same $ell <= 300$, a difference of about $7 %$. In the range $350 < n <= 2 dot 10^5$ the product predicts $26.4$ prime values, the direct sieve $24.6$, and $27$ are observed; the deficit of $(2,3)$ in @tab-heur therefore arises at $n <= 1000$. For the starting positions $(2,3)$ of Section 2.3, that is, $V(n) = 5 dot 3^n - 2^(n+1)$, the direct sieve gives $4.65$, confirming that these starting positions are better than the original ones. For the covered pairs of @prop-cover below the independence assumption fails completely.

  (b) _Algebraic factorisations._ By @eq-closed, $(q - p) V(n) = c q^n - p^n$ with $c = 2q - 2p + 1$. If $p$ is a perfect $k$th power and $c q^n$ is plus or minus a perfect $k$th power for all $n$ in some residue class modulo $k$, then $V(n)$ factors algebraically for these $n$, as a difference of $k$th powers or, for odd $k$, a sum. For example, for $(p,q) = (8,5)$ we have $3 V(n) = 5^(n+1) + 8^n$, a sum of two cubes when $n equiv 2 (mod 3)$, and indeed no $V(n)$ with $2 < n equiv 2 (mod 3)$ is prime. Local densities do not detect this. Among the coprime pairs with $2 <= p, q <= 16$ and $C_(p,q) > 0$, exactly six are affected: $(4,7)$ (for odd $n$) and $(8,3)$, $(8,5)$, $(8,7)$, $(8,9)$, $(8,15)$ (for one class modulo $3$). For these pairs the heuristic as stated does not apply.
] <rem-limits>

#figure(
  table(
    columns: 6, align: (center, center, center, center, center, center),
    table.header[*$(p,q)$*][*$N$*][*observed $pi_V (N)$*][*heuristic*][*$z$*][*$C_(p,q)$*],
    $(2,3)$, $100$, $15$, $19.5$, $-1.0$, $4.74$,
    $(2,3)$, $350$, $19$, $24.9$, $-1.2$, $4.74$,
    $(2,3)$, $1000$, $19$, $29.4$, $-1.9$, $4.74$,
    $(2,3)$, $3000$, $23$, $34.1$, $-1.9$, $4.74$,
    $(2,3)$, $10^4$, $29$, $39.3$, $-1.6$, $4.74$,
    $(2,3)$, $10^5$, $41$, $49.2$, $-1.2$, $4.74$,
    $(2,3)$, $2 dot 10^5$, $46$, $52.2$, $-0.9$, $4.74$,
    $(2,5)$, $350$, $13$, $12.3$, $0.2$, $3.12$,
    $(3,2)$, $350$, $4$, $4.6$, $-0.3$, $0.66$,
    $(5,2)$, $100$, $2$, $1.0$, $---$, $0$,
  ),
  caption: [Observed number of prime values $V(n)$, $0 <= n <= N$, against the heuristic; $z = ("observed" - "heuristic") slash sqrt("heuristic")$. For $(2,3)$ and $N >= 10^4$ the observed counts come from OEIS A095906. For $(5,2)$ the constant is $0$ by @prop-bad; the two primes are the small values $V(0) = 2$ and $V(1) = 5$.],
) <tab-heur>

The heuristic captures the logarithmic shape, gets the pairs $(2,5)$ and $(3,2)$ about right, and for $(2,3)$ it is good at the scale of $10^5$. At small $N$, however, the observed count for $(2,3)$ lags the prediction: there is no prime value at all for $282 <= n <= 1073$, although about $5.5$ were expected in $282 <= n <= 1000$ alone, an event of probability roughly $e^(-5.5) approx 0.4 %$ in a naive Poisson model. The larger data show that this lag was a fluctuation. The deficit is largest near $N = 10^3$ ($z = -1.9$) and shrinks to $z = -0.9$ at $N = 2 dot 10^5$, because the observed count catches up (27 primes between $N = 10^3$ and $2 dot 10^5$, against about $23$ predicted). In any case the heuristic explains why the orange curves flatten: $pi_V (N)$ grows like $log N$, while $pi(N)$ grows almost linearly. The expected number of primes diverges, so heuristically $V(n)$ is prime for infinitely many $n$; no proof is known to the author for any pair $(p,q)$.

== Which pairs $(p,q)$ are good? <sec-survey>

The same computation can be run for every pair. We took all $210$ ordered pairs with $2 <= p != q <= 16$ and counted the prime values $V(n)$, $0 <= n <= 1000$. Of these pairs, $82$ have a common factor and give at most the two values $V(0)$ and $V(1)$ (@prop-bad(1)); $29$ more are coprime but have $gcd(p, 2q + 1) > 1$, so that $C_(p,q) = 0$. Five of the remaining $99$ are covered by @prop-cover. For the other $94$ pairs, @tab-survey lists the best, and the heuristic can be tested: the total number of primes predicted is $910$ against $897$ observed, the correlation between prediction and observation per pair is $0.81$, and the standardised residuals $z$ have mean $0.01$ and standard deviation $0.87$. So on average the heuristic is well calibrated. Six of the $94$ pairs have algebraic factorisations (@rem-limits(b)); without them the remaining $88$ pairs have $855$ predicted against $826$ observed primes, correlation $0.83$, and residuals with mean $-0.05$ and standard deviation $0.82$, so the conclusion does not depend on them. The five covered pairs, for which the independence assumption behind $C_(p,q)$ fails, have $z$ between $-1.8$ and $-1.3$ (they have $C_(p,q) > 0$ but one or two primes).

#figure(
  table(
    columns: 5, align: (center, center, center, center, center),
    table.header[*$(p,q)$*][*observed*][*heuristic*][*$z$*][*$C_(p,q)$*],
    $(4,11)$, $21$, $14.7$, $+1.7$, $4.64$,
    $(5,14)$, $20$, $13.2$, $+1.9$, $4.52$,
    $(2,3)$, $19$, $29.4$, $-1.9$, $4.74$,
    $(7,2)$, $19$, $19.0$, $0.0$, $4.26$,
    $(8,5)$, $19$, $10.2$, $+2.7$, $2.56$,
    $(6,11)$, $18$, $12.4$, $+1.6$, $3.89$,
    $(2,9)$, $17$, $19.4$, $-0.5$, $5.76$,
    $(8,3)$, $17$, $11.4$, $+1.7$, $2.70$,
  ),
  caption: [The eight pairs $(p,q)$ with $2 <= p, q <= 16$ and the most prime values $V(n)$, $0 <= n <= 1000$. For $(8,5)$ and $(8,3)$, $V(n)$ factors algebraically in one residue class modulo $3$ (@rem-limits(b)), so their heuristic values and $z$ are not meaningful as stated.],
) <tab-survey>

Three conclusions follow. First, composite parameters are not hopeless: $(4,11)$, $(5,14)$ and $(6,11)$ do very well; among the pairs surveyed, only parameters with a common factor, or covered by @prop-bad and @prop-cover, are hopeless. Second, the order matters: $(3,2)$ finds only four primes up to $N = 350$ (@tab-heur), while $(2,3)$ finds nineteen. Third, the raw count at $N = 1000$ is noisy, and $(2,3)$ is only tied for third because of its negative fluctuation (it has the lowest $z$ of all $94$ pairs); what singles it out is the growth coefficient $C_(p,q) slash ln max(p,q)$ of the heuristic, which is $4.31$ for $(2,3)$ against $2.74$ for the runner-up $(5,6)$. Since $V(n)$ grows like $max(p,q)^n$, this coefficient governs the asymptotic yield: with the original starting positions, a half and a third are, in this heuristic sense, the best folding factors in the range. Other starting positions can do better (Section 2.3 and @rem-limits(a)).

// ---------- 4 ----------------------------------------------------------------
= Remainders and strips <sec-patterns>

Scatter plots of remainders of number-theoretic sequences often look almost random yet contain dense strips. In this section we explain the strips that appear for $V(n)$.

Reduce $V(n)$, for $(p,q) = (2,3)$, modulo $n$ and modulo $p_n$. @fig-remstrips shows both for $n <= 1000$. The left panel is almost random, but it contains conspicuous horizontal strips: at height $7$ for prime $n$, and further strips at heights $23$, $73$, $227$, $697$, made of composite $n$. The right panel has no visible structure at all; for $n <= 10^4$ the values $V(n) mod p_n$, divided by $p_n$, have mean $0.4997$ and a Kolmogorov--Smirnov distance of $0.0085$ from the uniform distribution, below the $5 %$ level $0.0136$.

#figure(
  image("figs/fig_strips.png", width: 100%),
  caption: [Left: $V(n) mod n$ for $(p,q) = (2,3)$ and $2 <= n <= 1000$; primes $n$ in orange lie on the line $y = 7$. Right: $V(n) mod p_n$ for $1 <= n <= 1000$.],
) <fig-remstrips>

The strips have a short explanation.

#proposition[
  Let $p != q$ be integers.
  + If $ell$ is a prime not dividing $q - p$, then $V(k ell) equiv V(k) (mod ell)$ for all $k >= 0$. In particular $V(ell) equiv 2q + 1 (mod ell)$.
  + If $n$ satisfies $gcd(n, q - p) = 1$, $p^n equiv p$ and $q^n equiv q (mod n)$, then $V(n) equiv 2q + 1 (mod n)$. This holds for every prime $n$ not dividing $q - p$ and for every Carmichael number $n$ coprime to $q - p$.
  + Let $k >= 1$ and let $ell$ be a prime not dividing $k (q - p)$ with $V(k ell) equiv V(k) (mod k)$. Then $V(k ell) equiv V(k) (mod k ell)$; in particular, if $k ell > V(k)$, the remainder of $V(k ell)$ modulo $k ell$ is exactly $V(k)$.
] <prop-fermat>

#proof[
  (1) By Fermat's little theorem $x^ell equiv x (mod ell)$ for every integer $x$, so $q^(k ell) equiv q^k$ and $p^(k ell) equiv p^k$, and $q - p$ is invertible modulo $ell$; apply @eq-closed. (2) By @eq-closed, $(q - p) V(n) = 2 q^n (q - p) + q^n - p^n equiv (q - p)(2q + 1) (mod n)$; cancel $q - p$. Primes satisfy $x^n equiv x$ by Fermat; for a Carmichael number $n$, Korselt's criterion gives $x^n equiv x$ modulo each of its (distinct) prime factors, hence modulo $n$. (3) Chinese remainder theorem, using (1) modulo $ell$.
]

For $(p,q) = (2,3)$ this says that $V(n) equiv 7 (mod n)$ for every prime $n$; for $n > 7$ this is the strip at height $7$. For $n = k ell$ with a small $k$ and a prime $ell$, $V(n) equiv V(k)$ modulo $n$ as soon as $V(k) mod k$ is compatible with $k ell$, which gives the strips at the heights $V(2) = 23$, $V(3) = 73$, $V(4) = 227$, $V(5) = 697$, and so on. The compatibility is guaranteed for every prime $ell > 3$ when $k in {1, 2, 3, 4, 6, 8, 9}$ (the sequence $V mod k$ is periodic with period $1$ or $2$, or $6$ for $k = 9$, and $k (ell - 1)$ is divisible by the period), and for $ell equiv 1 (mod 4)$ when $k = 5$ and $ell equiv 1 (mod 6)$ when $k = 7$. In @tab-strips the last column is reproduced exactly by this rule (with the requirement $k ell > V(k)$), and it accounts for at least $90 %$ of the points on each strip.

#figure(
  table(
    columns: 4, align: (center, center, center, center),
    table.header[*$k$*][*height $V(k)$*][*$n <= 10^5$ on the strip*][*of the form $n = k ell$, $ell$ prime*],
    $1$, $7$, $9635$, $9588$,
    $2$, $23$, $5232$, $5128$,
    $3$, $73$, $3664$, $3560$,
    $4$, $227$, $2908$, $2746$,
    $5$, $697$, $1169$, $1110$,
    $6$, $2123$, $2022$, $1857$,
    $7$, $6433$, $787$, $752$,
    $8$, $19427$, $1249$, $1132$,
    $9$, $58537$, $531$, $503$,
  ),
  caption: [Number of $n <= 10^5$ (with $n > V(k)$) with $V(n) mod n = V(k)$, and the number of these that have the form $n = k ell$ with a prime $ell$.],
) <tab-strips>

On the strip at height $7$, the points $n$ that are not prime are pseudoprimes in the following sense. Call a composite $n$ a _$V$-pseudoprime_ (for $(2,3)$) if $V(n) equiv 7 (mod n)$. There are $141$ of them below $2 dot 10^6$ and $106$ below $10^6$; the first are
$ &4, 20, 33, 44, 143, 391, 561, 1105, 1633, 1729, 2465, 2620, \
  &2701, 2821, 3445, 4097, 5041, 5420, 6601, 8911, dots $
By @prop-fermat(2) every Carmichael number is a $V$-pseudoprime, and indeed all $43$ Carmichael numbers below $10^6$ appear, starting with $561, 1105, 1729, 2465, 2821, 6601, 8911$. The other $63$ $V$-pseudoprimes below $10^6$ are sporadic composites such as $20$, $33$, $44$, $143$ and $391$; nine of them are even.

The congruence $V(n) equiv 7 (mod n)$ is a necessary condition for the primality of $n > 7$, in the style of a Fermat test. It is not a better one, however. Computing $V(n) mod n = (3 dot 3^n - 2^n) mod n$ takes two modular exponentiations, with bases $3$ and $2$, and the test with the same cost that requires $2^n equiv 2$ and $3^n equiv 3 (mod n)$ separately has only $69$ composite exceptions below $10^6$, against $106$ for $V$. (For comparison, there are $245$ odd composite $n < 10^6$ with $2^(n-1) equiv 1 (mod n)$ @psw1980.) Since the congruence for $V$ combines the two Fermat conditions into one, it cannot have fewer exceptions than requiring both.

#proposition[
  For all integers $p != q$ there are infinitely many composite $n$ with $V(n) equiv 2q + 1 (mod n)$.
] <prop-psp>

#proof[
  By @prop-fermat(2) every Carmichael number $n$ with $gcd(n, q - p) = 1$ satisfies the congruence. If $abs(q - p) = 1$ this condition is empty, and there are infinitely many Carmichael numbers by the theorem of Alford, Granville and Pomerance @agp1994. If $abs(q - p) >= 2$, Wright @wright2013 proved that there are infinitely many Carmichael numbers $n equiv 1 (mod abs(q - p))$, and these are coprime to $q - p$.
]



// ---------- 5 ----------------------------------------------------------------
= Code and data <sec-code>

All tables and figures are produced by the script `vishal_prime.py`, which accompanies this paper as an ancillary file together with the cached search results. The script checks the identities of Section 2 numerically (the folding rule against the closed form, the Collatz map, and the $m$-marker recurrence against exact rational arithmetic), and its subcommands `figures`, `survey`, `covers`, `heuristic` and `strips` regenerate Sections 3 and 4, while `mplace` regenerates the experiment of Section 2.3 (`mplace` and `heuristic` take a few minutes each). The search for $(2,3)$ up to $n = 7254$ takes a few minutes and is resumable; it is asserted to agree with the OEIS sequence A095906, which supplies the terms beyond $7254$, and for $n <= 350$ it is cross-checked with a Baillie--PSW test. The subcommand `miller` runs Miller's test for the prime values with $n <= 2115$ (about $40$ minutes on $11$ cores, resumable, with results in `miller_cache.json`). The core of the script is:

```python
def V(n, p, q):                      # numerator after n folds, p != q
    return 2 * q**n + (q**n - p**n) // (q - p)

def prime_ns(p, q, N):               # all n <= N with V(n) (probably) prime
    return [n for n in range(N + 1) if is_probable_prime(V(n, p, q))]
```

// ---------- 6 ----------------------------------------------------------------
= Open questions <sec-open>

+ *Covering sets.* @prop-cover gives a family covered by $2$ and one odd prime. Are there covers with more primes, or with moduli other than $2$, and can all pairs with $C_(p,q) > 0$ but vanishing yield be classified? In the survey, only the five pairs of the example appeared.
+ *Which pairs are best?* Is $(2,3)$ the pair with the largest growth coefficient $C_(p,q) slash ln max(p,q)$ among _all_ pairs, not only those with $p, q <= 16$? Since primality of $V(n)$ looks random once size and small-prime structure are accounted for, any learning-based search for good pairs should be judged against the baseline $C_(p,q)$.
+ *More place-holders.* In the generalisation of Section 2.3 the prime yield falls as $m$ grows; is there a natural variant, for instance with other starting positions or other folding rules, in which it does not?
+ *Other affine maps.* By @prop-collatz the construction iterates $x |-> (q x + 1) slash p$. What happens for $x |-> (q x + r) slash p$, other starting values and other starting positions of $A$ and $B$?
+ *Pseudoprimes.* There are infinitely many $V$-pseudoprimes for every pair (@prop-psp), but how fast does their number grow, and is the set of sporadic ones such as $20$, $33$ and $44$, which are not Carmichael numbers, thin?
+ *A better constant.* Can the correlations between the local factors (@rem-limits(a)) be built into a closed-form constant for exponential sequences of this kind, as is done for Proth and Riesel numbers by sieving over $n$, and does it remove the systematic part of the residuals?
+ *Infinitely many?* Is $3^(n+1) - 2^n$ prime for infinitely many $n$? The heuristic predicts infinitely many, but no proof is known to the author.

_Concluding remarks._ The folding construction yields a two-parameter family of sequences with an explicit closed form and a Collatz-type iteration. Their prime values are governed by two competing effects, the growth in size and the small-prime structure, and the heuristic of Section 3.3 accounts for both over a wide range of parameters and fold counts. The exceptions found are finite covering phenomena (@prop-bad and @prop-cover) and algebraic factorisations (@rem-limits), and the main open questions concern the classification of such exceptions and of the extremal pairs.

// ---------- acknowledgements ---------------------------------------------------
#heading(numbering: none)[Acknowledgements and use of AI]

The folding construction is due to the author. For this version the author used Claude (Anthropic) for assistance with derivations in Sections 2 to 4, with the computations behind the tables and figures, with the comparison against OEIS data, and with typesetting. The statements in this paper can be re-checked with the accompanying script, and the author takes responsibility for its contents.

#bibliography("refs.bib", style: "ieee")
