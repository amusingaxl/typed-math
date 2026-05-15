# Typed Math Semantics

This document is the normative behavior map for the split Typed Math source
layout. Type-specific operation tables live in `docs/types/`; a consolidated
operation matrix lives in `docs/OPERATIONS.md`.

## Source Layout

| Source file | Normative docs | Responsibility |
| --- | --- | --- |
| `src/internal/TypedMathTypes.sol` | this file | `Wad`, `WadFactor`, `Ray`, `Rad`, constants, errors, global bindings |
| `src/internal/TypedMathOperators.sol` | this file and type docs | free-function shims for overloaded operators |
| `src/internal/WadMath.sol` | [types/Wad.md](types/Wad.md) | wad quantities and wad-target conversions |
| `src/internal/WadFactorMath.sol` | [types/WadFactor.md](types/WadFactor.md) | dimensionless wad-scale factors |
| `src/internal/RayMath.sol` | [types/Ray.md](types/Ray.md) | ray values and ray-target conversions |
| `src/internal/RadMath.sol` | [types/Rad.md](types/Rad.md) | rad values and rad-producing cross-unit operations |
| `src/TypedMath.sol` | this file and type docs | canonical facade and namespaced helpers |

`TypedMath.sol` is the canonical consumer import. The split files are source
organization; they do not change the public API.

Use [OPERATIONS.md](OPERATIONS.md) for a one-page reference of every public
operation and its rounding behavior.

## Facade Decision

`src/TypedMath.sol` is intentionally a catch-all export facade. Consumers should
not have to know which internal file owns a type, helper, constant, error, or
operator shim. A single import keeps the API stable while the implementation can
remain split by type for reviewability.

This also matches Solidity's current ergonomics around user-defined value
types. Operator overloads and global member-style helpers depend on source-unit
level `using` declarations, so the facade gives consumers one import path that
brings the complete typed surface into scope:

```solidity
import {Rad, Ray, TypedMath, Wad, WadFactor} from "typed-math/src/TypedMath.sol";
```

The internal files are part of the repository's implementation layout, not a
recommended consumer import surface. They may be useful for audits and source
navigation, but `src/TypedMath.sol` is the compatibility boundary.

## Units

| Type | Underlying type | Scale | Meaning |
| --- | --- | --- | --- |
| `Wad` | `uint256` | `10**18` | unsigned user-facing quantity |
| `WadFactor` | `uint256` | `10**18` | unsigned dimensionless multiplier or ratio |
| `Ray` | `uint256` | `10**27` | unsigned rate, index, or price factor |
| `Rad` | `uint256` | `10**45` | unsigned internal accounting quantity |

The raw wrapped integer is always the stored representation. The human value is
`raw / scale`.

Same scale does not imply same dimension. `Wad` represents an amount, while
`WadFactor` represents a multiplier such as a fee, penalty, percentage, auction
parameter, or ratio.

## Global Bindings

`src/internal/TypedMathTypes.sol` owns global operator and member-helper bindings because
Solidity requires global `using` directives for UDVTs to be defined in the same
source unit as the type.

Operators are same-type only:

| Type | Operators |
| --- | --- |
| `Wad` | `+`, `-`, `==`, `!=`, `<`, `<=`, `>`, `>=` |
| `WadFactor` | `+`, `-`, `*`, `/`, `==`, `!=`, `<`, `<=`, `>`, `>=` |
| `Ray` | `+`, `-`, `*`, `/`, `==`, `!=`, `<`, `<=`, `>`, `>=` |
| `Rad` | `+`, `-`, `==`, `!=`, `<`, `<=`, `>`, `>=` |

Solidity user-defined operator overloads cannot express mixed-unit results such
as `Wad * Ray -> Rad` or `Rad / Ray -> Wad`. Those operations use named
functions or member-style helpers instead.

## DS-Math Lineage

Typed Math is a spiritual successor to DS-Math, not a drop-in replacement.
Formula-level DS-Math compatibility is limited to named unsigned wad/ray
helpers:

| Helper | DS-Math formula |
| --- | --- |
| `wmul(WadFactor, WadFactor)` | `(x * y + WAD / 2) / WAD` |
| `wdiv(WadFactor, WadFactor)` | `(x * WAD + y / 2) / y` |
| `rmul(Ray, Ray)` | `(x * y + RAY / 2) / RAY` |
| `rdiv(Ray, Ray)` | `(x * RAY + y / 2) / y` |

Amount-by-factor helpers, `Wad` quantity ratios, `Rad`, cross-unit helpers,
operators, `*Down`, `*Up`, `*Mod`, conversions, `min`, `max`, and global member
syntax are Typed Math extensions.

## Rounding Policy

Typed Math uses explicit names for rounding behavior:

| Family | Rounding |
| --- | --- |
| `wmul`, `wdiv`, `rmul`, `rdiv` | half up, matching DS-Math formula shape |
| `wmulDown`, `wdivDown`, `rmulDown`, `rdivDown` | floor/truncation toward zero |
| `wdivUp`, `rdivUp`, `divUp` | ceil/toward positive infinity |
| `wdivMod`, `rdivMod` | raw remainder of the scaled numerator |

For this unsigned-only API, `Down` is equivalent to floor/truncation toward
zero, and `Up` is equivalent to ceil/toward positive infinity.

The `%` operator is intentionally not overloaded. Solidity would require a
typed `WadFactor` or `Ray` return value, but the fixed-point division remainder
is a raw residue of the scaled numerator, not a normalized fixed-point value.
Use `wdivMod` or `rdivMod`.

For down division plus mod:

```text
N = x * SCALE
q = divDown(x, y)
r = divMod(x, y)
N == y * q + r
r < y
```

## Conversions

Raw integer conversions multiply by the target scale:

| Conversion | Formula |
| --- | --- |
| `uint256 -> Wad` | `x * 10**18` |
| `uint256 -> WadFactor` | `x * 10**18` |
| `uint256 -> Ray` | `x * 10**27` |
| `uint256 -> Rad` | `x * 10**45` |

Widening conversions multiply by the scale difference:

| Conversion | Formula |
| --- | --- |
| `Wad -> Ray` | `wad * 10**9` |
| `Wad -> Rad` | `wad * 10**27` |
| `Ray -> Rad` | `ray * 10**18` |

Exact narrowing conversions divide by the scale difference and revert with
`PrecisionLoss()` unless the raw value is divisible by that factor:

| Conversion | Requirement | Formula |
| --- | --- | --- |
| `Ray -> Wad` | `ray % 10**9 == 0` | `ray / 10**9` |
| `Rad -> Ray` | `rad % 10**18 == 0` | `rad / 10**18` |
| `Rad -> Wad` | `rad % 10**27 == 0` | `rad / 10**27` |

Intentional lossy conversions use `truncWad` and `truncRay`.

## Errors

| Error | Meaning |
| --- | --- |
| `DivisionByZero()` | a denominator was zero |
| `PrecisionLoss()` | an exact narrowing conversion would lose precision |

Overflow and underflow use Solidity checked arithmetic and revert with Solidity
panic errors unless a helper documents a custom error.

## Excluded Operations

`Rad * Rad`, `Rad / Rad`, and `Rad.div(Rad)` are intentionally excluded.
Maker-style rad values are already the product of wad and ray units; same-unit
fixed-point multiplication would produce a `10**90` intermediate unit outside
this library's unit model.
