# Errata and deviations

This comparison uses the [source of Hexagon 2611.00657v1](../paper/sections/core.tex). Locations use the source's equation labels. An erratum means an error in a source assertion. A deviation records a change in scope or formulation. Each distinct choice counts once. No erratum was found in the matrix argument underlying `kernel_rigidity_matrix`. Its axiom audit allows the standard Lean principles `propext`, `Classical.choice` and `Quot.sound`.

| Source | Errata | Deviations |
| --- | ---: | ---: |
| Hexagon 2611.00657v1, matrix argument | 0 | 3 |

## Excursion moments and resolvent

### Errata

None.

### Deviations

1. **Equation `eq:H11`.** The paper identifies the occurrence and duration moment matrices by integration of a killed semigroup. In [`matrix_factors_nonsingular`](../KernelRigidity.lean), both matrices are defined by the products in the equation. Nonsingularity of the occurrence matrix is an explicit hypothesis. The theorem covers square real matrices on any finite index type.
2. **Equation `eq:H12`.** The paper uses transience of the hidden block. [`kernel_rigidity_matrix`](../KernelRigidity.lean) assumes that the shifted block is nonsingular and then works for every real shift meeting that hypothesis. [`kernel_rigidity_units`](../KernelRigidity.lean) proves the underlying identity with invertible elements of a real algebra, preserving the order of the factors.
3. **Hidden block preceding `eq:H11`.** [`twoHiddenKilledBlock_shifted_det_pos`](../KernelRigidity.lean) derives positivity of the shifted determinant for two states with strictly positive total visible exit rates, nonnegative internal rates and a nonnegative shift. This sufficient condition covers only the indicated rate range.

## Proof route and scope

The paper multiplies out the resolvent identity. Lean explicitly constructs the invertible factorization of the matrix pencil, then cancels the factors. The proofs of the Markov representation, entropy bounds, classification and statistical claims lie outside this formalization. The separate [interval computation](../paper/anc/certify_I2.py) is independent of the Lean proof. There are no additional reference-only sources.
