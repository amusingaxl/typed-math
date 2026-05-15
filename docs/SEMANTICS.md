# Typed Math Semantics

This document is the normative behavior specification for `TypedMath.sol`.

## Units

| Type | Underlying type | Scale | Meaning |
| --- | --- | --- | --- |
| `Wad` | `uint256` | `10**18` | unsigned 18-decimal quantity |
| `WadFactor` | `uint256` | `10**18` | unsigned dimensionless 18-decimal factor |
| `Ray` | `uint256` | `10**27` | unsigned 27-decimal rate, index, or price factor |
| `Rad` | `uint256` | `10**45` | unsigned 45-decimal internal accounting quantity |

The raw wrapped integer is always the stored representation. The human value is
`raw / scale`.

Same scale does not imply same dimension. `Wad` represents an amount, while
`WadFactor` represents a multiplier such as a fee, penalty, percentage, auction
parameter, or ratio.

## DS-Math Lineage and Compatibility

Typed Math is designed as a spiritual successor to DS-Math, not a byte-for-byte
or drop-in replacement. The goal is to preserve DS-Math's core unsigned
wad-scale factor and ray fixed-point formulas while making units explicit in
modern Solidity.

The DS-Math-compatible arithmetic formulas are preserved in the named
factor/ray helpers:

- `TypedMath.wmul(WadFactor, WadFactor)`, equivalent to DS-Math `wmul`.
- `TypedMath.wdiv(WadFactor, WadFactor)`, equivalent to DS-Math `wdiv`.
- `TypedMath.rmul(Ray, Ray)`, equivalent to DS-Math `rmul`.
- `TypedMath.rdiv(Ray, Ray)`, equivalent to DS-Math `rdiv`.

Those named operations use the same unsigned half-up formulas as DS-Math.
Same-unit `WadFactor` and `Ray` operators are Typed Math extensions that
truncate toward zero, matching Solidity integer division intuition.

Typed Math extensions outside DS-Math are:

- user-defined value types for compile-time unit separation;
- global same-unit operators and member-style helpers;
- `Rad` typed APIs;
- `WadFactor` dimensional APIs;
- down-rounding same-unit `WadFactor` and `Ray` operators;
- cross-unit `wad * ray -> rad` and `rad / ray|wad` helpers;
- amount-by-factor and wad quantity-ratio helpers;
- unsigned `*Down`, `*Mod`, `wdivUp`, `rdivUp`, and cross-unit `divUp` helpers;
- same-unit `min` and `max` helpers;
- exact and truncating conversion helpers.

Audits should treat operators, `Rad`, cross-unit, `*Down`, `*Mod`, `wdivUp` /
`rdivUp` / `divUp`, `min`/`max`, and conversion APIs as Typed Math-specific
semantics, not inherited Maker DS-Math behavior.

## Operator Availability

Solidity user-defined operator overloads require the operands and return value
to use the same user-defined value type, except comparisons, which return
`bool`. For that reason, same-unit arithmetic uses operators, while cross-unit
arithmetic uses `TypedMath` functions or member-style helpers.

Examples:

```solidity
WadFactor z = xFactor * yFactor; // supported: WadFactor * WadFactor -> WadFactor
Rad r = TypedMath.mul(wad, ray); // supported: Wad, Ray -> Rad
Rad r2 = wad.mul(ray);           // supported member-style equivalent
```

`wad * ray`, `wad * factor`, and `rad / wad` are intentionally not operators
because Solidity cannot bind those signatures. `Wad * Wad` and `Wad / Wad` are
also unavailable as operators because same-scale quantity multiplication is not
a Maker-style dimension.

## Unsigned Arithmetic

All integer addition, subtraction, and multiplication intermediates use
Solidity checked arithmetic. Overflow and underflow revert with Solidity panic
errors.

### Operator Rounding Policy

Same-scale `WadFactor` and `Ray` operators use down-rounding semantics whenever
fixed-point rescaling divides an intermediate value. This keeps operator
behavior close to Solidity integer arithmetic: quotient-only operations expose
the truncated quotient, and any discarded amount is available through explicit
raw remainder helpers.

Typed Math uses `Down` and `Up` in public helper names. Because this API is
unsigned-only, `Down` is equivalent to floor/truncation toward zero, and `Up`
is equivalent to ceil/toward positive infinity.

The DS-Math half-up formulas remain available through the named `wmul`,
`wdiv`, `rmul`, and `rdiv` helpers. Use those names when DS-Math rounding is
required.

The `%` operator is intentionally not overloaded. Solidity would require a
typed `WadFactor` or `Ray` return value, but the fixed-point division remainder
is a raw residue of the scaled numerator, not a normalized fixed-point value.
Use `wdivMod` or `rdivMod` instead.

| Operation | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `Wad + Wad` | `Wad` | `x + y` | exact |
| `WadFactor + WadFactor` | `WadFactor` | `x + y` | exact |
| `Ray + Ray` | `Ray` | `x + y` | exact |
| `Rad + Rad` | `Rad` | `x + y` | exact |
| `Wad - Wad` | `Wad` | `x - y` | exact |
| `WadFactor - WadFactor` | `WadFactor` | `x - y` | exact |
| `Ray - Ray` | `Ray` | `x - y` | exact |
| `Rad - Rad` | `Rad` | `x - y` | exact |
| `Wad, Ray` / `TypedMath.mul(Wad, Ray)` | `Rad` | `wad * ray` | exact raw multiplication |
| `Ray, Wad` / `TypedMath.mul(Ray, Wad)` | `Rad` | `ray * wad` | exact raw multiplication |
| `Wad.wmul(WadFactor)` / `TypedMath.wmul(Wad, WadFactor)` | `Wad` | `(x * factor + WAD / 2) / WAD` | Maker half-up |
| `WadFactor.wmul(Wad)` / `TypedMath.wmul(WadFactor, Wad)` | `Wad` | `(factor * x + WAD / 2) / WAD` | Maker half-up |
| `WadFactor.wmul(WadFactor)` / `TypedMath.wmul(WadFactor, WadFactor)` | `WadFactor` | `(x * y + WAD / 2) / WAD` | Maker half-up |
| `Wad.wmulDown(WadFactor)` / `TypedMath.wmulDown(Wad, WadFactor)` | `Wad` | `(x * factor) / WAD` | truncates toward zero |
| `WadFactor.wmulDown(Wad)` / `TypedMath.wmulDown(WadFactor, Wad)` | `Wad` | `(factor * x) / WAD` | truncates toward zero |
| `WadFactor * WadFactor` / `TypedMath.wmulDown(WadFactor, WadFactor)` | `WadFactor` | `(x * y) / WAD` | truncates toward zero |
| `WadFactor.wmulDown(WadFactor)` / `TypedMath.wmulDown(WadFactor, WadFactor)` | `WadFactor` | `(x * y) / WAD` | truncates toward zero |
| `Ray.rmul(Ray)` / `TypedMath.rmul(Ray, Ray)` | `Ray` | `(x * y + RAY / 2) / RAY` | Maker half-up |
| `Ray * Ray` / `TypedMath.rmulDown(Ray, Ray)` | `Ray` | `(x * y) / RAY` | truncates toward zero |
| `Ray.rmulDown(Ray)` / `TypedMath.rmulDown(Ray, Ray)` | `Ray` | `(x * y) / RAY` | truncates toward zero |
| `Rad.div(Ray)` / `TypedMath.div(Rad, Ray)` | `Wad` | `rad / ray` | truncates toward zero |
| `Rad.div(Wad)` / `TypedMath.div(Rad, Wad)` | `Ray` | `rad / wad` | truncates toward zero |
| `Wad.wdiv(Wad)` / `TypedMath.wdiv(Wad, Wad)` | `WadFactor` | `(x * WAD + y / 2) / y` | Maker half-up |
| `Wad.wdiv(WadFactor)` / `TypedMath.wdiv(Wad, WadFactor)` | `Wad` | `(x * WAD + factor / 2) / factor` | Maker half-up |
| `WadFactor.wdiv(WadFactor)` / `TypedMath.wdiv(WadFactor, WadFactor)` | `WadFactor` | `(x * WAD + y / 2) / y` | Maker half-up |
| `Wad.wdivDown(Wad)` / `TypedMath.wdivDown(Wad, Wad)` | `WadFactor` | `(x * WAD) / y` | truncates toward zero |
| `Wad.wdivDown(WadFactor)` / `TypedMath.wdivDown(Wad, WadFactor)` | `Wad` | `(x * WAD) / factor` | truncates toward zero |
| `WadFactor / WadFactor` / `TypedMath.wdivDown(WadFactor, WadFactor)` | `WadFactor` | `(x * WAD) / y` | truncates toward zero |
| `WadFactor.wdivDown(WadFactor)` / `TypedMath.wdivDown(WadFactor, WadFactor)` | `WadFactor` | `(x * WAD) / y` | truncates toward zero |
| `Wad.wdivMod(Wad)` / `TypedMath.wdivMod(Wad, Wad)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `WadFactor.wdivMod(WadFactor)` / `TypedMath.wdivMod(WadFactor, WadFactor)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `Ray.rdiv(Ray)` / `TypedMath.rdiv(Ray, Ray)` | `Ray` | `(x * RAY + y / 2) / y` | Maker half-up |
| `Ray / Ray` / `TypedMath.rdivDown(Ray, Ray)` | `Ray` | `(x * RAY) / y` | truncates toward zero |
| `Ray.rdivDown(Ray)` / `TypedMath.rdivDown(Ray, Ray)` | `Ray` | `(x * RAY) / y` | truncates toward zero |
| `Ray.rdivMod(Ray)` / `TypedMath.rdivMod(Ray, Ray)` | `uint256` | `(x * RAY) % y` | raw remainder |
| `Rad.divUp(Ray)` / `TypedMath.divUp(Rad, Ray)` | `Wad` | `ceil(rad / ray)` | up toward positive infinity |
| `Rad.divUp(Wad)` / `TypedMath.divUp(Rad, Wad)` | `Ray` | `ceil(rad / wad)` | up toward positive infinity |
| `Wad.wdivUp(Wad)` / `TypedMath.wdivUp(Wad, Wad)` | `WadFactor` | `ceil((x * WAD) / y)` | up toward positive infinity |
| `Wad.wdivUp(WadFactor)` / `TypedMath.wdivUp(Wad, WadFactor)` | `Wad` | `ceil((x * WAD) / factor)` | up toward positive infinity |
| `WadFactor.wdivUp(WadFactor)` / `TypedMath.wdivUp(WadFactor, WadFactor)` | `WadFactor` | `ceil((x * WAD) / y)` | up toward positive infinity |
| `Ray.rdivUp(Ray)` / `TypedMath.rdivUp(Ray, Ray)` | `Ray` | `ceil((x * RAY) / y)` | up toward positive infinity |
| `Wad.min(Wad)` / `TypedMath.min(Wad, Wad)` | `Wad` | `x <= y ? x : y` | exact raw comparison |
| `WadFactor.min(WadFactor)` / `TypedMath.min(WadFactor, WadFactor)` | `WadFactor` | `x <= y ? x : y` | exact raw comparison |
| `Ray.min(Ray)` / `TypedMath.min(Ray, Ray)` | `Ray` | `x <= y ? x : y` | exact raw comparison |
| `Rad.min(Rad)` / `TypedMath.min(Rad, Rad)` | `Rad` | `x <= y ? x : y` | exact raw comparison |
| `Wad.max(Wad)` / `TypedMath.max(Wad, Wad)` | `Wad` | `x >= y ? x : y` | exact raw comparison |
| `WadFactor.max(WadFactor)` / `TypedMath.max(WadFactor, WadFactor)` | `WadFactor` | `x >= y ? x : y` | exact raw comparison |
| `Ray.max(Ray)` / `TypedMath.max(Ray, Ray)` | `Ray` | `x >= y ? x : y` | exact raw comparison |
| `Rad.max(Rad)` / `TypedMath.max(Rad, Rad)` | `Rad` | `x >= y ? x : y` | exact raw comparison |

Division by zero reverts with `DivisionByZero()`.

For `wdivDown(Wad, Wad)`, `wdivDown(WadFactor, WadFactor)`, and
`rdivDown(Ray, Ray)`, the matching raw mod helpers expose the remainder needed
to reconstruct the scaled numerator:

```text
N = x * SCALE
q = divDown(x, y)
r = divMod(x, y)
N == y * q + r
r < y
```

## Quantity Ratios

Quantity ratios return dimensionless `WadFactor` values scaled by `10**18`.
They are not same-unit fixed-point multiplication or raw unit conversion.

`Wad.wdiv(Wad)` and `TypedMath.wdiv(Wad, Wad)` are wad quantity-ratio helpers.
They use the same half-up formula shape as DS-Math `wdiv`, but return a
`WadFactor` to make the dimension explicit.

## Conversions

Conversion helpers are exposed through `TypedMath`, for example
`TypedMath.toWad(1)`, `TypedMath.toRay(wad)`, and `TypedMath.truncWad(ray)`.
Raw integer conversions multiply by the target unit scale:

| Conversion | Formula |
| --- | --- |
| `uint256 -> Wad` | `x * 10**18` |
| `uint256 -> Ray` | `x * 10**27` |
| `uint256 -> Rad` | `x * 10**45` |
| `uint256 -> WadFactor` | `x * 10**18` |

`TypedMath.toWadFactor(1)` represents 100%. Use explicit helpers for
sub-100% percentages:

| Helper | Result | Meaning |
| --- | --- | --- |
| `toWadFactor(num, den)` | `(num * 10**18 + den / 2) / den` | arbitrary fraction |
| `pctToWadFactor(5)` | raw `0.05e18` | 5% |
| `bpsToWadFactor(50)` | raw `0.005e18` | 0.50% |
| `bpsToWadFactor(1_00)` | raw `0.01e18` | 1%, using two-decimal bps notation |
| `bpsToWadFactor(100_00)` | raw `1e18` | 100%, using two-decimal bps notation |

`toWadFactor(Wad)` and `toWad(WadFactor)` are explicit semantic casts. They
preserve the raw value and do not rescale.

Widening conversions multiply by the scale factor and are exact unless the
checked multiplication overflows.

| Conversion | Formula |
| --- | --- |
| `Wad -> Ray` | `wad * 10**9` |
| `Wad -> Rad` | `wad * 10**27` |
| `Ray -> Rad` | `ray * 10**18` |

Exact narrowing conversions divide by the scale factor and revert with
`PrecisionLoss()` if the raw value is not divisible by that factor.

| Conversion | Divisibility requirement | Formula |
| --- | --- | --- |
| `Ray -> Wad` | `ray % 10**9 == 0` | `ray / 10**9` |
| `Rad -> Ray` | `rad % 10**18 == 0` | `rad / 10**18` |
| `Rad -> Wad` | `rad % 10**27 == 0` | `rad / 10**27` |

Intentional lossy conversions are named by rounding direction:

| Function | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `truncWad(Ray)` | `Wad` | `ray / 10**9` | truncates toward zero |
| `truncWad(Rad)` | `Wad` | `rad / 10**27` | truncates toward zero |
| `truncRay(Rad)` | `Ray` | `rad / 10**18` | truncates toward zero |

## Excluded Operations

`Rad * Rad`, `Rad / Rad`, and `Rad.div(Rad)` are intentionally excluded. Maker-style
rad values are already the product of wad and ray units; same-unit fixed-point
multiplication would produce a `10**90` intermediate unit that is outside this
library's unit model.
