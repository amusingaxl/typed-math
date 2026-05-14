# Audit Readiness

This repository treats `docs/SEMANTICS.md` as the normative specification for
`src/TypedMath.sol`.

## Compatibility Claims

Typed Math is a spiritual successor to DS-Math, not a drop-in replacement. The
DS-Math-compatible subset is limited to unsigned same-unit wad/ray multiplication
and division:

- `Wad * Wad`, equivalent to DS-Math `wmul`;
- `Wad / Wad`, equivalent to DS-Math `wdiv`;
- `Ray * Ray`, equivalent to DS-Math `rmul`;
- `Ray / Ray`, equivalent to DS-Math `rdiv`.

Everything else is a Typed Math extension: `Rad`, cross-unit helpers, unsigned
`divUp` helpers, same-unit `min`/`max` helpers, conversion helpers, and global
member syntax.

## Required Local Checks

Run these before review:

```sh
forge fmt --check
forge test -vvv
forge test --fuzz-runs 10000
TYPED_MATH_ORACLE_SEED=typed-math-oracle TYPED_MATH_ORACLE_CASES=64 forge test --match-contract TypedMathOracleTest -vvv
forge coverage --no-match-coverage TypedMathHalmos
halmos --match-contract TypedMathHalmos
```

The oracle test uses Forge FFI and `tools/generate_typed_math_vectors.py` to
generate seeded Python BigInt vectors at test time. Record
`TYPED_MATH_ORACLE_SEED` and `TYPED_MATH_ORACLE_CASES` with any failure so the
case can be reproduced.

## CI Coverage

`.github/workflows/ci.yml` runs:

- formatting;
- the full Forge suite;
- a high-run Forge fuzz pass;
- a fixed oracle seed sweep;
- Halmos symbolic checks.

## Known Tooling Boundaries

Forge fuzzing samples concrete inputs and should be run with multiple seeds and
higher run counts before audit handoff. Halmos performs bounded symbolic
execution; the included properties intentionally use narrower integer widths
where needed to keep arithmetic inside non-overflowing domains and make the
proved property precise.
