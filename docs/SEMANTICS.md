# Typed Math Semantics

This document is the normative behavior specification for `TypedMath.sol`.

## Units

| Type | Underlying type | Scale | Meaning |
| --- | --- | --- | --- |
| `Wad` | `uint256` | `10**18` | unsigned 18-decimal fixed point |
| `Ray` | `uint256` | `10**27` | unsigned 27-decimal fixed point |
| `Rad` | `uint256` | `10**45` | unsigned 45-decimal fixed point |
| `SignedWad` | `int256` | `10**18` | signed 18-decimal fixed point |
| `SignedRay` | `int256` | `10**27` | signed 27-decimal fixed point |
| `SignedRad` | `int256` | `10**45` | signed 45-decimal fixed point |

The raw wrapped integer is always the stored representation. The human value is
`raw / scale`.

## DS-Math Lineage and Compatibility

Typed Math is designed as a spiritual successor to DS-Math, not a byte-for-byte or drop-in replacement. The goal is to preserve DS-Math's core unsigned wad/ray fixed-point arithmetic semantics while making units explicit in modern Solidity.

The DS-Math-compatible arithmetic subset is:

- `Wad * Wad -> Wad`, equivalent to DS-Math `wmul`.
- `Wad / Wad -> Wad`, equivalent to DS-Math `wdiv`.
- `Ray * Ray -> Ray`, equivalent to DS-Math `rmul`.
- `Ray / Ray -> Ray`, equivalent to DS-Math `rdiv`.

Those operations use the same unsigned half-up formulas as DS-Math.

Typed Math extensions outside DS-Math are:

- user-defined value types for compile-time unit separation;
- global same-unit operators and member-style helpers;
- `Rad`, `SignedWad`, `SignedRay`, and `SignedRad` typed APIs;
- cross-unit `wad * ray -> rad` and `rad / ray|wad` helpers;
- exact and truncating conversion helpers;
- signed same-unit wad/ray multiplication and division, which round half away
  from zero.

Audits should treat the signed API and conversion API as Typed Math-specific
semantics, not inherited Maker DS-Math behavior.

## Operator Availability

Solidity user-defined operator overloads require the operands and return value
to use the same user-defined value type, except comparisons, which return
`bool`. For that reason, same-unit arithmetic uses operators, while cross-unit
arithmetic uses `TypedMath` functions or member-style helpers.

Examples:

```solidity
Wad z = xWad * yWad;           // supported: Wad * Wad -> Wad
Rad r = TypedMath.mul(wad, ray); // supported: Wad, Ray -> Rad
Rad r2 = wad.mul(ray);           // supported member-style equivalent
```

`wad * ray` and `rad / wad` are intentionally not operators because Solidity
cannot bind those signatures.

## Unsigned Arithmetic

All integer addition, subtraction, and multiplication intermediates use
Solidity checked arithmetic. Overflow and underflow revert with Solidity panic
errors.

| Operation | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `Wad + Wad` | `Wad` | `x + y` | exact |
| `Wad - Wad` | `Wad` | `x - y` | exact |
| `Wad * Wad` | `Wad` | `(x * y + WAD / 2) / WAD` | Maker half-up |
| `Wad / Wad` | `Wad` | `(x * WAD + y / 2) / y` | Maker half-up |
| `Ray + Ray` | `Ray` | `x + y` | exact |
| `Ray - Ray` | `Ray` | `x - y` | exact |
| `Ray * Ray` | `Ray` | `(x * y + RAY / 2) / RAY` | Maker half-up |
| `Ray / Ray` | `Ray` | `(x * RAY + y / 2) / y` | Maker half-up |
| `Rad + Rad` | `Rad` | `x + y` | exact |
| `Rad - Rad` | `Rad` | `x - y` | exact |
| `Wad, Ray` | `Rad` | `wad * ray` | exact raw multiplication |
| `Ray, Wad` | `Rad` | `ray * wad` | exact raw multiplication |
| `Rad, Ray` | `Wad` | `rad / ray` | truncates toward zero |
| `Rad, Wad` | `Ray` | `rad / wad` | truncates toward zero |

Division by zero reverts with `DivisionByZero()`.

## Signed Arithmetic

Signed arithmetic follows the same dimensional rules as unsigned arithmetic.
Signed same-unit wad/ray multiplication and division are Typed Math extensions,
not Maker DS-Math operations.

| Operation | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `SignedWad + SignedWad` | `SignedWad` | `x + y` | exact |
| `SignedWad - SignedWad` | `SignedWad` | `x - y` | exact |
| `SignedWad * SignedWad` | `SignedWad` | `round((x * y) / WAD)` | half away from zero |
| `SignedWad / SignedWad` | `SignedWad` | `round((x * WAD) / y)` | half away from zero |
| `SignedRay + SignedRay` | `SignedRay` | `x + y` | exact |
| `SignedRay - SignedRay` | `SignedRay` | `x - y` | exact |
| `SignedRay * SignedRay` | `SignedRay` | `round((x * y) / RAY)` | half away from zero |
| `SignedRay / SignedRay` | `SignedRay` | `round((x * RAY) / y)` | half away from zero |
| `SignedRad + SignedRad` | `SignedRad` | `x + y` | exact |
| `SignedRad - SignedRad` | `SignedRad` | `x - y` | exact |
| `SignedWad, SignedRay` | `SignedRad` | `wad * ray` | exact raw multiplication |
| `SignedRay, SignedWad` | `SignedRad` | `ray * wad` | exact raw multiplication |
| `SignedRad, SignedRay` | `SignedWad` | `rad / ray` | truncates toward zero |
| `SignedRad, SignedWad` | `SignedRay` | `rad / wad` | truncates toward zero |

Division by zero reverts with `DivisionByZero()`.

## Conversions

Conversion helpers are exposed through `TypedMath`, for example
`TypedMath.toWad(1)`, `TypedMath.toRay(wad)`, and `TypedMath.truncWad(ray)`.
Raw integer conversions multiply by the target unit scale:

| Conversion | Formula |
| --- | --- |
| `uint256 -> Wad` | `x * 10**18` |
| `uint256 -> Ray` | `x * 10**27` |
| `uint256 -> Rad` | `x * 10**45` |
| `int256 -> SignedWad` | `x * 10**18` |
| `int256 -> SignedRay` | `x * 10**27` |
| `int256 -> SignedRad` | `x * 10**45` |

Widening conversions multiply by the scale factor and are exact unless the
checked multiplication overflows.

| Conversion | Formula |
| --- | --- |
| `Wad -> Ray` | `wad * 10**9` |
| `Wad -> Rad` | `wad * 10**27` |
| `Ray -> Rad` | `ray * 10**18` |
| `SignedWad -> SignedRay` | `wad * 10**9` |
| `SignedWad -> SignedRad` | `wad * 10**27` |
| `SignedRay -> SignedRad` | `ray * 10**18` |

Exact narrowing conversions divide by the scale factor and revert with
`PrecisionLoss()` if the raw value is not divisible by that factor.

| Conversion | Divisibility requirement | Formula |
| --- | --- | --- |
| `Ray -> Wad` | `ray % 10**9 == 0` | `ray / 10**9` |
| `Rad -> Ray` | `rad % 10**18 == 0` | `rad / 10**18` |
| `Rad -> Wad` | `rad % 10**27 == 0` | `rad / 10**27` |
| `SignedRay -> SignedWad` | `ray % 10**9 == 0` | `ray / 10**9` |
| `SignedRad -> SignedRay` | `rad % 10**18 == 0` | `rad / 10**18` |
| `SignedRad -> SignedWad` | `rad % 10**27 == 0` | `rad / 10**27` |

Intentional lossy conversions are named by rounding direction:

| Function | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `truncWad(Ray)` | `Wad` | `ray / 10**9` | truncates toward zero |
| `truncRay(Rad)` | `Ray` | `rad / 10**18` | truncates toward zero |
| `truncWad(Rad)` | `Wad` | `rad / 10**27` | truncates toward zero |
| `truncSignedWad(SignedRay)` | `SignedWad` | `ray / 10**9` | truncates toward zero |
| `truncSignedRay(SignedRad)` | `SignedRay` | `rad / 10**18` | truncates toward zero |
| `truncSignedWad(SignedRad)` | `SignedWad` | `rad / 10**27` | truncates toward zero |

Signed-to-unsigned conversions revert with `NegativeToUnsigned()` for negative
raw values. Unsigned-to-signed conversions revert with
`UnsignedToSignedOverflow()` when the raw value exceeds `int256.max`.

## Excluded Operations

`Rad * Rad`, `Rad / Rad`, `SignedRad * SignedRad`, and `SignedRad / SignedRad`
are intentionally excluded. Maker-style rad values are already the product of
wad and ray units; same-unit fixed-point multiplication would produce a
`10**90` intermediate unit that is outside this library's unit model.

Mixed signed/unsigned arithmetic is intentionally excluded. Convert explicitly
at signed/unsigned boundaries.
