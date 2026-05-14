# Typed Math

Typed Math is a modern, typed spiritual successor to DS-Math for MakerDAO-style fixed-point units. It preserves DS-Math's core unsigned wad/ray arithmetic semantics while using Solidity user-defined value types, operator overloads, and explicit conversion helpers to make unit mistakes harder to write.

- `Wad`: unsigned 18-decimal fixed point, scaled by `10**18`
- `Ray`: unsigned 27-decimal fixed point, scaled by `10**27`
- `Rad`: unsigned 45-decimal fixed point, scaled by `10**45`

Typed Math is not a drop-in replacement for DS-Math. Its DS-Math-compatible subset is unsigned same-unit wad/ray multiplication and division: `wmul`, `wdiv`, `rmul`, and `rdiv`. Typed rad arithmetic, unsigned `divUp`, conversion APIs, and member-style helpers are Typed Math extensions.

## DS-Math Lineage

DS-Math made fixed-point wad/ray arithmetic practical in production Solidity. Typed Math keeps that semantic core and makes the units first-class types:

- unsigned `Wad * Wad`, `Wad / Wad`, `Ray * Ray`, and `Ray / Ray` use DS-Math's half-up formulas;
- cross-unit `Wad, Ray -> Rad` and `Rad, Ray|Wad -> Wad|Ray` operations encode Maker-style dimensional intent;
- conversions are explicit, with exact helpers that revert on precision loss and truncating helpers for intentional loss.

## Installation

This repository is a Foundry package. Add it as a dependency with your preferred Foundry workflow, then import the types and helpers you need:

```solidity
import {
    Wad,
    Ray,
    Rad,
    TypedMath
} from "typed-math/src/TypedMath.sol";
```

If you vendor the source directly, import from the local path:

```solidity
import {Wad, Ray, Rad} from "./TypedMath.sol";
```

## Basic Usage

Wrap raw scaled integers at the boundary of your system:

```solidity
Wad price = Wad.wrap(1_500e18);
Wad amount = Wad.wrap(2e18);

Wad notional = price * amount; // wmul, returns Wad
uint256 raw = Wad.unwrap(notional);
```

Same-unit arithmetic uses normal Solidity operators:

```solidity
Wad total = Wad.wrap(1e18) + Wad.wrap(2e18);
Wad diff = Wad.wrap(3e18) - Wad.wrap(1e18);
Wad product = Wad.wrap(2e18) * Wad.wrap(3e18);
Wad ratio = Wad.wrap(1e18) / Wad.wrap(2e18);

bool ok = Wad.wrap(1e18) < Wad.wrap(2e18);
```

The same operations are also available through the `TypedMath` namespace:

```solidity
Wad total = TypedMath.add(Wad.wrap(1e18), Wad.wrap(2e18));
Wad product = TypedMath.mul(Wad.wrap(2e18), Wad.wrap(3e18));
Wad ratio = TypedMath.div(Wad.wrap(1e18), Wad.wrap(2e18));
Wad roundedUp = TypedMath.divUp(Wad.wrap(1), Wad.wrap(3e18));
Wad lower = TypedMath.min(Wad.wrap(1e18), Wad.wrap(2e18));
Wad upper = TypedMath.max(Wad.wrap(1e18), Wad.wrap(2e18));

Ray rayProduct = TypedMath.mul(Ray.wrap(2e27), Ray.wrap(3e27));
Rad radTotal = TypedMath.add(Rad.wrap(1e45), Rad.wrap(2e45));
```

And through member-style helpers:

```solidity
Wad total = Wad.wrap(1e18).add(Wad.wrap(2e18));
Wad product = Wad.wrap(2e18).mul(Wad.wrap(3e18));
Wad ratio = Wad.wrap(1e18).div(Wad.wrap(2e18));
Wad roundedUp = Wad.wrap(1).divUp(Wad.wrap(3e18));
Wad lower = Wad.wrap(1e18).min(Wad.wrap(2e18));
Wad upper = Wad.wrap(1e18).max(Wad.wrap(2e18));

Ray rayProduct = Ray.wrap(2e27).mul(Ray.wrap(3e27));
Rad radTotal = Rad.wrap(1e45).add(Rad.wrap(2e45));
```

`Wad * Wad` and `Wad / Wad` use MakerDAO half-up rounding. `Ray * Ray` and `Ray / Ray` do the same at ray scale.
`divUp` is an explicit helper that rounds up toward positive infinity.
The full normative behavior table lives in [docs/SEMANTICS.md](docs/SEMANTICS.md).
The audit checklist and formal-check workflow live in [docs/AUDIT.md](docs/AUDIT.md).

## Cross-Unit Arithmetic

Solidity operator overloading cannot express `Wad * Ray -> Rad` or `Rad / Wad -> Ray` with `/` and `*`. User-defined binary operators must return the same user-defined value type as the left operand, and the second operand must also match that type.

Typed Math exposes both namespaced functions and member-style helpers for cross-unit operations:

```solidity
Wad wad = Wad.wrap(2e18);
Ray ray = Ray.wrap(3e27);
Rad a = TypedMath.mul(wad, ray); // 6e45
Rad b = wad.mul(ray);            // 6e45

Rad six = Rad.wrap(6e45);
Ray three = Ray.wrap(3e27);

Wad asWad = TypedMath.div(six, three); // 2e18
Ray asRay = TypedMath.div(six, wad);   // 3e27
Wad asWadUp = TypedMath.divUp(Rad.wrap(5), Ray.wrap(2)); // 3

Wad alsoWad = six.div(three); // 2e18
Ray alsoRay = six.div(wad);   // 3e27
Wad alsoWadUp = Rad.wrap(5).divUp(Ray.wrap(2)); // 3
```

## Arithmetic Semantics

| Expression | Result | Semantics |
| --- | --- | --- |
| `Wad + Wad` | `Wad` | checked integer addition |
| `Wad - Wad` | `Wad` | checked integer subtraction |
| `Wad * Wad` | `Wad` | Maker `wmul`: `(x * y + WAD / 2) / WAD` |
| `Wad / Wad` | `Wad` | Maker `wdiv`: `(x * WAD + y / 2) / y` |
| `TypedMath.add(Wad, Wad)` | `Wad` | checked integer addition |
| `TypedMath.sub(Wad, Wad)` | `Wad` | checked integer subtraction |
| `TypedMath.mul(Wad, Wad)` | `Wad` | Maker `wmul` |
| `TypedMath.div(Wad, Wad)` | `Wad` | Maker `wdiv` |
| `TypedMath.divUp(Wad, Wad)` | `Wad` | `ceil((x * WAD) / y)` |
| `TypedMath.min(Wad, Wad)` | `Wad` | lower raw value |
| `TypedMath.max(Wad, Wad)` | `Wad` | higher raw value |
| `Wad.add(Wad)` | `Wad` | checked integer addition |
| `Wad.sub(Wad)` | `Wad` | checked integer subtraction |
| `Wad.mul(Wad)` | `Wad` | Maker `wmul` |
| `Wad.div(Wad)` | `Wad` | Maker `wdiv` |
| `Wad.divUp(Wad)` | `Wad` | `ceil((x * WAD) / y)` |
| `Wad.min(Wad)` | `Wad` | lower raw value |
| `Wad.max(Wad)` | `Wad` | higher raw value |
| `Ray * Ray` | `Ray` | Maker `rmul`: `(x * y + RAY / 2) / RAY` |
| `Ray / Ray` | `Ray` | Maker `rdiv`: `(x * RAY + y / 2) / y` |
| `TypedMath.add(Ray, Ray)` | `Ray` | checked integer addition |
| `TypedMath.sub(Ray, Ray)` | `Ray` | checked integer subtraction |
| `TypedMath.mul(Ray, Ray)` | `Ray` | Maker `rmul` |
| `TypedMath.div(Ray, Ray)` | `Ray` | Maker `rdiv` |
| `TypedMath.divUp(Ray, Ray)` | `Ray` | `ceil((x * RAY) / y)` |
| `TypedMath.min(Ray, Ray)` | `Ray` | lower raw value |
| `TypedMath.max(Ray, Ray)` | `Ray` | higher raw value |
| `Ray.add(Ray)` | `Ray` | checked integer addition |
| `Ray.sub(Ray)` | `Ray` | checked integer subtraction |
| `Ray.mul(Ray)` | `Ray` | Maker `rmul` |
| `Ray.div(Ray)` | `Ray` | Maker `rdiv` |
| `Ray.divUp(Ray)` | `Ray` | `ceil((x * RAY) / y)` |
| `Ray.min(Ray)` | `Ray` | lower raw value |
| `Ray.max(Ray)` | `Ray` | higher raw value |
| `TypedMath.add(Rad, Rad)` | `Rad` | checked integer addition |
| `TypedMath.sub(Rad, Rad)` | `Rad` | checked integer subtraction |
| `TypedMath.min(Rad, Rad)` | `Rad` | lower raw value |
| `TypedMath.max(Rad, Rad)` | `Rad` | higher raw value |
| `Rad.add(Rad)` | `Rad` | checked integer addition |
| `Rad.sub(Rad)` | `Rad` | checked integer subtraction |
| `Rad.min(Rad)` | `Rad` | lower raw value |
| `Rad.max(Rad)` | `Rad` | higher raw value |
| `TypedMath.mul(Wad, Ray)` | `Rad` | raw multiplication |
| `TypedMath.mul(Ray, Wad)` | `Rad` | raw multiplication |
| `TypedMath.div(Rad, Ray)` | `Wad` | raw division |
| `TypedMath.div(Rad, Wad)` | `Ray` | raw division |
| `TypedMath.divUp(Rad, Ray)` | `Wad` | `ceil(rad / ray)` |
| `TypedMath.divUp(Rad, Wad)` | `Ray` | `ceil(rad / wad)` |
| `Wad.mul(Ray)` | `Rad` | raw multiplication |
| `Ray.mul(Wad)` | `Rad` | raw multiplication |
| `Rad.div(Ray)` | `Wad` | raw division |
| `Rad.div(Wad)` | `Ray` | raw division |
| `Rad.divUp(Ray)` | `Wad` | `ceil(rad / ray)` |
| `Rad.divUp(Wad)` | `Ray` | `ceil(rad / wad)` |

## Conversions

Widening conversions multiply by the scale difference and are exact:

```solidity
Wad oneWad = TypedMath.toWad(1); // 1e18
Ray oneRay = TypedMath.toRay(1); // 1e27
Rad oneRad = TypedMath.toRad(1); // 1e45

Ray ray = TypedMath.toRay(Wad.wrap(2e18)); // 2e27
Rad radFromWad = TypedMath.toRad(Wad.wrap(2e18)); // 2e45
Rad radFromRay = TypedMath.toRad(Ray.wrap(2e27)); // 2e45
```

Narrowing conversions are exact by default and revert with `PrecisionLoss` when precision would be lost:

```solidity
Wad wad = TypedMath.toWad(Ray.wrap(2e27)); // ok
Wad lossy = TypedMath.toWad(Ray.wrap(1e9 + 1)); // reverts
```

Use truncation helpers when unsigned precision loss is intentional:

```solidity
Wad wad = TypedMath.truncWad(Ray.wrap(1e9 + 1)); // 1
Ray ray = TypedMath.truncRay(Rad.wrap(1e18 + 1)); // 1
Wad wadFromRad = TypedMath.truncWad(Rad.wrap(1e27 + 1)); // 1
```

## Raw Values

The value types are thin wrappers around integers. Use `wrap` and `unwrap` only at boundaries:

```solidity
Wad wad = Wad.wrap(rawWad);
uint256 raw = Wad.unwrap(wad);
```

Inside business logic, keep values typed. This lets the compiler reject accidental operations such as adding a wad to a ray.

## Errors

| Error | Meaning |
| --- | --- |
| `DivisionByZero()` | A denominator was zero. |
| `PrecisionLoss()` | An exact narrowing conversion would lose precision. |

## Development

Run the test suite:

```sh
forge test -vvv
```

The oracle tests use Forge FFI to generate seeded Python BigInt vectors on the fly:

```sh
python3 tools/generate_typed_math_vectors.py
```

Vary the oracle seed or case count when running Forge:

```sh
TYPED_MATH_ORACLE_SEED="$(date +%s)" TYPED_MATH_ORACLE_CASES=64 forge test --match-contract TypedMathOracleTest -vvv
```

Run the audit-oriented checks locally:

```sh
forge test --fuzz-runs 10000
halmos --match-contract TypedMathHalmos
```

Format Solidity:

```sh
forge fmt
```
