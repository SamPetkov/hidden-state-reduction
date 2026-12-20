# Entropy production under hidden-state reduction

[Single-column PDF](reading-edition/main.pdf) · [LaTeX source](reading-edition/main.tex)

Samuil Petkov · Department of Physics, École normale supérieure, Université PSL

[Hexagon 2611.00657v1](https://hexagonmath.org/2611.00657v1) · [PDF](https://hexagonmath.org/pdf/2611.00657v1) · [LaTeX source](paper/main.tex)

Can a smaller hidden model match the observed data exactly and still overestimate dissipation? The paper gives a chain with three hidden states for which every exact fit using two hidden states produces more than sixty times the true entropy production. It also characterizes when the reduction is safe and shows why finite observation can miss a persistent bias. The [earlier example](https://github.com/SamPetkov/hidden-state-dissipation-gap) gives background on the obstruction.

<!-- mathematical-illustration -->
## How can a rarely visited state still account for 5% of the time?

Suppose a sensor can tell when a system leaves either of two visible states, but everything in between looks the same. One hidden state averages ten visits per 10,000 time units, with a mean stay of 50 units. Now reduce the entry rate tenfold and raise the mean stay to 500 units. Its share of time stays fixed, even as a short recording becomes more likely to miss it.

That slow state matters when estimating entropy production, a measure of how different a process looks under time reversal. In the paper’s three-hidden-state example, a two-hidden-state model can reproduce the observed time shares, flows between labels, excursion frequencies and mean durations exactly. Yet every such fit overestimates entropy production by a factor exceeding 60. The paper characterizes when a two-state hidden budget preserves the lowest compatible value.

![A rectangle gets taller and narrower as visits become rarer and longer. The slow state keeps a five percent share of time.](docs/intuition/motion.gif)

The rectangle uses the slow state’s exact stationary entry rate and mean residence time from the example, with rounded readouts for a range of parameter values.

[Reproduce the animation](docs/intuition/make_motion.py)
<!-- /mathematical-illustration -->

## Check the family of examples

The [family argument](paper/sections/family.tex) reduces the lower-bound calculation to a box for the fit parameters. The [published checker](paper/anc/certify_I2.py) verifies the flow formulas symbolically, then bounds them over the box with rational intervals. For $0 \lt \varepsilon \le 1/1000$, the target is $7/5$. Use Python 3 with SymPy and leave Python assertions enabled.

~~~sh
python -m pip install sympy==1.14.0
python -B paper/anc/certify_I2.py
~~~

The reference run produced 941 splits and 2,824 certified cells. The paper derives the parameter box and relates the interval bound to entropy production.

## Check the matrix identity in Lean

The [matrix argument](paper/sections/core.tex) writes the occurrence and first duration moment matrices as $R=AK^{-1}C$ and $L=AK^{-2}C$. Their combination determines the resolvent through

$$R(R+sL)^{-1}R = A(K+sI)^{-1}C.$$

[KernelRigidity.lean](KernelRigidity.lean) checks this identity when $R$ and $K+sI$ are nonsingular. It also derives invertibility of the factors and proves positivity of the shifted determinant for a two-state block with positive exit rates. [Audit.lean](Audit.lean) prints the axioms of all four theorems. The entropy inequalities and stochastic representation remain part of the mathematical argument in the paper.

Install [Elan](https://github.com/leanprover/elan) and Git. The project pins Lean 4.27.0 and Mathlib [a3a10db](https://github.com/leanprover-community/mathlib4/tree/a3a10db0e9d66acbebf76c5e6a135066525ac900). Run from the repository root.

~~~sh
lake exe cache get Mathlib.Algebra.Algebra.Basic Mathlib.Data.Real.Basic Mathlib.LinearAlgebra.Matrix.NonsingularInverse Mathlib.Tactic.Group
lake build KernelRigidity
lake env lean Audit.lean
~~~

The expected axiom set is contained in `propext`, `Classical.choice` and `Quot.sound`.

## Errata and deviations

The [comparison with Hexagon v1](docs/ERRATA-AND-DEVIATIONS.md) records zero errata and three deviations for the algebraic results.

## Source and attribution

The [paper directory](paper/) reproduces the published Hexagon source unchanged under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Cite Samuil Petkov and the version linked above. Files outside that directory are separate companion materials and carry no additional license grant.
