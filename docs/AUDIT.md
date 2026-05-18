# Audit Readiness

This repository treats `docs/SEMANTICS.md`, `docs/OPERATIONS.md`, and
`docs/types/` as the normative specification for the split Typed Math source
layout.

## Compatibility Claims

Typed Math is a spiritual successor to DS-Math, not a drop-in replacement. Its
DS-Math-compatible claims are formula-level claims for named unsigned
factor/ray multiplication and division helpers:

- `TypedMath.wmul(WadFactor, WadFactor)`, equivalent to DS-Math `wmul`;
- `TypedMath.wdiv(WadFactor, WadFactor)`, equivalent to DS-Math `wdiv`;
- `TypedMath.rmul(Ray, Ray)`, equivalent to DS-Math `rmul`;
- `TypedMath.rdiv(Ray, Ray)`, equivalent to DS-Math `rdiv`.

Everything else is a Typed Math extension: operators, `Wad`, `Rad`,
amount-by-factor helpers, wad quantity-ratio helpers, cross-unit helpers,
unsigned `*Down`, `*DownMod`, `wdivUp` / `rdivUp` / `divUp` helpers, same-unit
`min`/`max` helpers, conversion helpers, global member syntax, and the separate
signed delta facade.

Type-specific operation surfaces are documented in:

- `docs/OPERATIONS.md`, the consolidated operation matrix;
- `docs/types/Wad.md`;
- `docs/types/WadFactor.md`;
- `docs/types/Ray.md`;
- `docs/types/Rad.md`;
- `docs/types/Delta.md`.

## Signed Delta Decision

`TypedMathDelta.sol` models signed changes to unsigned state, not full signed
fixed-point balances. This is intended for Vat-style `dink`, `dart`, and rate
change flows where storage remains unsigned but external call parameters carry
signed deltas.

The delta facade is opt-in and does not install global member helpers on the
core unsigned types. Consumers may enable member syntax locally with
`using WadDeltaMath for Wad`, `using RayDeltaMath for Ray`, and
`using RadDeltaMath for Rad`.

Audit review should treat delta behavior as a Typed Math extension. The main
edge cases are `type(int256).min`, unsigned state underflow or overflow when a
delta is applied, and signed product overflow when multiplying an unsigned unit
by a signed delta.

## Operator Rounding Decision

Same-scale `WadFactor` and `Ray` operators intentionally truncate toward zero
when a fixed-point rescale divides an intermediate value. This aligns operator
behavior with Solidity integer division and keeps quotient/remainder
reconstruction explicit for `wdivDownMod(Wad, Wad)`,
`wdivDownMod(WadFactor, WadFactor)`, and `rdivDownMod(Ray, Ray)`:

For this unsigned-only API, public `Down` helpers are floor/truncation-toward-zero
helpers, and public `Up` helpers are ceil/toward-positive-infinity helpers.

```text
N = x * SCALE
q = wdivDown(x, y) or rdivDown(x, y)
r = wdivDownMod(x, y) or rdivDownMod(x, y)
N == y * q + r
r < y
```

Named `wmul`, `wdiv`, `rmul`, and `rdiv` preserve DS-Math half-up behavior. The
`%` operator is not overloaded because the remainder is a raw `uint256` residue,
not a normalized `WadFactor` or `Ray`. `wdivDownMod` and `rdivDownMod` must not
be paired with half-up `wdiv` or `rdiv` quotients.

## Semantic Cast Decision

Raw-preserving amount/factor reinterpretation uses `asWad(WadFactor)` and
`asWadFactor(Wad)`. These helpers intentionally do not use `to*` names because
they are not conversions and do not rescale. Audit review should treat any
`as*` call as a deliberate dimensional reinterpretation across the `Wad` /
`WadFactor` boundary.

## Wad Division Overload Decision

`wdiv(Wad, Wad)` and `wdiv(Wad, WadFactor)` are intentionally retained as
overloads. They do not create hidden numeric divergence: when the denominator
raw values are equal, both compute the same wad-scale quotient. The difference
is dimensional intent and return type. `Wad / Wad` forms a `WadFactor` ratio;
`Wad / WadFactor` divides an amount by a factor and returns `Wad`.

The audit mitigation is therefore not to remove these overloads, but to remove
misleading raw `to*` casts and document the overload semantics clearly. Economic
formulas should use explicit intermediate variables when the ratio-vs-amount
distinction is material to review.

## Required Local Checks

Run these before review:

```sh
forge fmt --check
forge test -vvv
forge test --fuzz-runs 10000
TYPED_MATH_ORACLE_SEED=typed-math-oracle TYPED_MATH_ORACLE_CASES=64 forge test --match-contract TypedMathOracleTest -vvv
forge coverage --no-match-coverage TypedMathHalmos
halmos
halmos --config halmos.strict.toml
```

The oracle test uses Forge FFI and `tools/generate_typed_math_vectors.py` to
generate seeded Python BigInt vectors at test time. Record
`TYPED_MATH_ORACLE_SEED` and `TYPED_MATH_ORACLE_CASES` with any failure so the
case can be reproduced.

`halmos.toml` defines the default symbolic lane: run every `TypedMathHalmos`
property with Halmos' default panic policy and statistics enabled. This lane is
used for broad formula equivalence, including the `uint32` fixed-point formula
checks.

`halmos.strict.toml` defines the second Halmos command as a strict
arithmetic-panic lane. It is limited to `check_fullWidth*` and
`check_symbolic*` properties, which are written to prove expected success/revert
boundaries around full-width arithmetic, custom division-by-zero errors,
conversion overflow, and precision-loss errors. This is a separate config file
because Halmos only accepts one `[global]` profile per TOML config.

## CI Coverage

`.github/workflows/ci.yml` runs:

- formatting;
- the full Forge suite;
- a high-run Forge fuzz pass;
- a fixed oracle seed sweep;
- the default Halmos symbolic lane;
- the strict Halmos arithmetic-panic boundary lane.

## Known Tooling Boundaries

Forge fuzzing samples concrete inputs and should be run with multiple seeds and
higher run counts before audit handoff. Halmos performs bounded symbolic
execution, so the suite separates formula proofs from boundary proofs.

The formula checks intentionally use `uint32` inputs. That is wide enough to
exercise arbitrary symbolic values in the chosen domain while keeping decimal
fixed-point intermediates inside a tractable non-overflowing range. The
full-width and symbolic-boundary checks separately cover `uint256` overflow,
underflow, division-by-zero, conversion overflow, precision loss, and exact
rounding boundaries.

Halmos includes deterministic quotient/remainder reconstruction checks for
`wdivDownMod` and `rdivDownMod`. Arbitrary denominator coverage for the same invariant
is handled by Forge fuzzing and the Python BigInt oracle; symbolic modulo with
large decimal scales and symbolic denominators is intentionally avoided because
it causes solver timeouts without improving the precision of the stated
property.

Do not run the full suite with `--panic-error-codes '*'` as the required audit
command. In that mode Halmos also has to prove that every intermediate
decimal-scale checked arithmetic expression in the formula properties cannot
overflow, which currently makes those proofs impractical. Strict
arithmetic-panic checking is instead applied to the properties whose purpose is
to characterize full-width success/revert boundaries.
