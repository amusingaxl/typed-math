# Typed Math

Typed Math is a modern, typed spiritual successor to DS-Math for MakerDAO-style fixed-point units. It preserves DS-Math's core unsigned factor/ray arithmetic formulas while using Solidity user-defined value types, operator overloads, and explicit conversion helpers to make unit mistakes harder to write.

- `Wad`: unsigned 18-decimal quantity, scaled by `10**18`
- `WadFactor`: unsigned dimensionless 18-decimal factor, scaled by `10**18`
- `Ray`: unsigned 27-decimal rate, index, or price factor, scaled by `10**27`
- `Rad`: unsigned 45-decimal internal accounting quantity, scaled by `10**45`

Typed Math is not a drop-in replacement for DS-Math. Same scale does not imply same dimension: `Wad` is a quantity, while `WadFactor` is a multiplier such as a fee, penalty, percentage, auction parameter, or ratio. Typed rad arithmetic, unsigned `wdivUp` / `rdivUp`, conversion APIs, and member-style helpers are Typed Math extensions.

## DS-Math Lineage

DS-Math made fixed-point wad/ray arithmetic practical in production Solidity. Typed Math keeps that semantic core and makes the units first-class types:

- named unsigned `wmul`, `wdiv`, `rmul`, and `rdiv` helpers use DS-Math's half-up formulas;
- same-type `WadFactor` and `Ray` operators use down-rounding semantics;
- `Wad.wdiv(Wad) -> WadFactor` models quantity ratios;
- cross-unit `Wad, Ray -> Rad` and `Rad, Ray|Wad -> Wad|Ray` operations encode Maker-style dimensional intent;
- conversions are explicit, with exact helpers that revert on precision loss and truncating helpers for intentional loss.

## Installation

This repository is a Foundry package. Add it as a dependency with your preferred Foundry workflow, then import the types and helpers you need:

```solidity
import {
    Wad,
    WadFactor,
    Ray,
    Rad,
    TypedMath
} from "typed-math/src/TypedMath.sol";
```

If you vendor the source directly, import from the local path:

```solidity
import {Wad, WadFactor, Ray, Rad} from "./TypedMath.sol";
```

## Basic Usage

Wrap raw scaled integers at the boundary of your system. Use `WadFactor` for dimensionless factors:

```solidity
Wad amount = Wad.wrap(2e18);
WadFactor fee = TypedMath.bpsToWadFactor(50); // 0.50%

Wad charged = amount.wmul(fee); // raw 0.01e18
uint256 raw = Wad.unwrap(charged);
```

Same-unit quantity addition, subtraction, and comparisons use normal Solidity operators:

```solidity
Wad total = Wad.wrap(1e18) + Wad.wrap(2e18);
Wad diff = Wad.wrap(3e18) - Wad.wrap(1e18);
WadFactor ratio = Wad.wrap(1e18).wdiv(Wad.wrap(2e18));

bool ok = Wad.wrap(1e18) < Wad.wrap(2e18);
```

The same operations are also available through the `TypedMath` namespace:

```solidity
Wad total = TypedMath.add(Wad.wrap(1e18), Wad.wrap(2e18));
Wad product = TypedMath.wmul(Wad.wrap(2e18), TypedMath.toWadFactor(3));
WadFactor ratio = TypedMath.wdiv(Wad.wrap(1e18), Wad.wrap(2e18));
WadFactor roundedUp = TypedMath.wdivUp(Wad.wrap(1), Wad.wrap(3e18));
Wad lower = TypedMath.min(Wad.wrap(1e18), Wad.wrap(2e18));
Wad upper = TypedMath.max(Wad.wrap(1e18), Wad.wrap(2e18));

WadFactor fivePct = TypedMath.pctToWadFactor(5);
WadFactor onePct = TypedMath.bpsToWadFactor(1_00);
Ray rayProduct = TypedMath.rmul(Ray.wrap(2e27), Ray.wrap(3e27));
Rad radTotal = TypedMath.add(Rad.wrap(1e45), Rad.wrap(2e45));
```

And through member-style helpers:

```solidity
Wad total = Wad.wrap(1e18).add(Wad.wrap(2e18));
Wad product = Wad.wrap(2e18).wmul(TypedMath.toWadFactor(3));
WadFactor ratio = Wad.wrap(1e18).wdiv(Wad.wrap(2e18));
WadFactor roundedUp = Wad.wrap(1).wdivUp(Wad.wrap(3e18));
Wad lower = Wad.wrap(1e18).min(Wad.wrap(2e18));
Wad upper = Wad.wrap(1e18).max(Wad.wrap(2e18));

Ray rayProduct = Ray.wrap(2e27).rmul(Ray.wrap(3e27));
Rad radTotal = Rad.wrap(1e45).add(Rad.wrap(2e45));
```

## Overloaded Operators

Importing `TypedMath.sol` brings the global operator bindings for the typed
units into scope. Operators are intentionally limited to same-type operations
because Solidity user-defined operator overloads cannot express mixed-unit
results such as `Wad * Ray -> Rad` or `Rad / Ray -> Wad`.

| Type | Operators | Result | Semantics |
| --- | --- | --- | --- |
| `Wad` | `+`, `-` | `Wad` | checked raw integer addition/subtraction |
| `Wad` | `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw integer comparison |
| `WadFactor` | `+`, `-` | `WadFactor` | checked raw integer addition/subtraction |
| `WadFactor` | `*` | `WadFactor` | `wmulDown`, equivalent to `(x * y) / WAD` |
| `WadFactor` | `/` | `WadFactor` | `wdivDown`, equivalent to `(x * WAD) / y` |
| `WadFactor` | `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw integer comparison |
| `Ray` | `+`, `-` | `Ray` | checked raw integer addition/subtraction |
| `Ray` | `*` | `Ray` | `rmulDown`, equivalent to `(x * y) / RAY` |
| `Ray` | `/` | `Ray` | `rdivDown`, equivalent to `(x * RAY) / y` |
| `Ray` | `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw integer comparison |
| `Rad` | `+`, `-` | `Rad` | checked raw integer addition/subtraction |
| `Rad` | `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw integer comparison |

```solidity
Wad total = Wad.wrap(1e18) + Wad.wrap(2e18);
bool underLimit = total <= Wad.wrap(5e18);

WadFactor fee = TypedMath.bpsToWadFactor(50);
WadFactor penalty = TypedMath.pctToWadFactor(5);
WadFactor combined = fee + penalty;
WadFactor compoundedDown = fee * penalty;

Ray next = Ray.wrap(1.01e27) * Ray.wrap(1.02e27);
Ray quotientDown = next / Ray.wrap(1.01e27);

Rad debt = Rad.wrap(1e45) + Rad.wrap(2e45);
```

`Wad * Wad` and `Wad / Wad` are intentionally unavailable as operators. Use `WadFactor` for multiplication and `Wad.wdiv(Wad) -> WadFactor` for ratios. `WadFactor` and `Ray` `*` and `/` operators truncate toward zero so quotient/remainder reasoning matches Solidity-style division. Use named `wmul`, `wdiv`, `rmul`, and `rdiv` when DS-Math half-up rounding is required. Use `wdivMod` and `rdivMod` when you need the raw remainder; `%` is intentionally not overloaded.

Typed Math uses `Down` and `Up` in public helper names. For this unsigned-only API, `Down` means floor/truncation toward zero, and `Up` means ceil/toward positive infinity.
The full normative behavior table lives in [docs/SEMANTICS.md](docs/SEMANTICS.md).
The audit checklist and formal-check workflow live in [docs/AUDIT.md](docs/AUDIT.md).

## Cross-Unit Arithmetic

Solidity operator overloading cannot express `Wad * Ray -> Rad`, `Wad * WadFactor -> Wad`, or `Rad / Wad -> Ray` with `/` and `*`. User-defined binary operators must return the same user-defined value type as the left operand, and the second operand must also match that type.

Typed Math exposes both namespaced functions and member-style helpers for cross-unit operations:

```solidity
Wad wad = Wad.wrap(2e18);
Ray ray = Ray.wrap(3e27);
Rad a = TypedMath.mul(wad, ray); // raw 6e45
Rad b = wad.mul(ray);            // raw 6e45

Rad six = Rad.wrap(6e45);
Ray three = Ray.wrap(3e27);

Wad asWad = TypedMath.div(six, three); // raw 2e18
Ray asRay = TypedMath.div(six, wad);   // raw 3e27
Wad asWadUp = TypedMath.divUp(Rad.wrap(5), Ray.wrap(2)); // raw 3

Wad alsoWad = six.div(three); // raw 2e18
Ray alsoRay = six.div(wad);   // raw 3e27
Wad alsoWadUp = Rad.wrap(5).divUp(Ray.wrap(2)); // raw 3
```

## Quantity Ratios

Dividing two quantities produces a dimensionless factor. For wad quantities this
uses `wdiv` because wad ratios are common in user-facing fixed-point logic:

```solidity
Wad collateral = Wad.wrap(150e18);
Wad debt = Wad.wrap(100e18);

WadFactor collateralization = collateral.wdiv(debt); // raw 1.5e18
WadFactor collateralizationUp = collateral.wdivUp(debt);
```

`Rad / Rad` is not an operator, and `Rad.div(Rad)` is not part of the API.

## Arithmetic Semantics

| Expression | Result | Semantics |
| --- | --- | --- |
| `Wad + Wad` | `Wad` | checked integer addition |
| `TypedMath.add(Wad, Wad)` | `Wad` | checked integer addition |
| `Wad.add(Wad)` | `Wad` | checked integer addition |
| `WadFactor + WadFactor` | `WadFactor` | checked integer addition |
| `TypedMath.add(WadFactor, WadFactor)` | `WadFactor` | checked integer addition |
| `WadFactor.add(WadFactor)` | `WadFactor` | checked integer addition |
| `Ray + Ray` | `Ray` | checked integer addition |
| `TypedMath.add(Ray, Ray)` | `Ray` | checked integer addition |
| `Ray.add(Ray)` | `Ray` | checked integer addition |
| `Rad + Rad` | `Rad` | checked integer addition |
| `TypedMath.add(Rad, Rad)` | `Rad` | checked integer addition |
| `Rad.add(Rad)` | `Rad` | checked integer addition |
| `Wad - Wad` | `Wad` | checked integer subtraction |
| `TypedMath.sub(Wad, Wad)` | `Wad` | checked integer subtraction |
| `Wad.sub(Wad)` | `Wad` | checked integer subtraction |
| `WadFactor - WadFactor` | `WadFactor` | checked integer subtraction |
| `TypedMath.sub(WadFactor, WadFactor)` | `WadFactor` | checked integer subtraction |
| `WadFactor.sub(WadFactor)` | `WadFactor` | checked integer subtraction |
| `Ray - Ray` | `Ray` | checked integer subtraction |
| `TypedMath.sub(Ray, Ray)` | `Ray` | checked integer subtraction |
| `Ray.sub(Ray)` | `Ray` | checked integer subtraction |
| `Rad - Rad` | `Rad` | checked integer subtraction |
| `TypedMath.sub(Rad, Rad)` | `Rad` | checked integer subtraction |
| `Rad.sub(Rad)` | `Rad` | checked integer subtraction |
| `TypedMath.mul(Wad, Ray)` | `Rad` | raw multiplication |
| `Wad.mul(Ray)` | `Rad` | raw multiplication |
| `TypedMath.mul(Ray, Wad)` | `Rad` | raw multiplication |
| `Ray.mul(Wad)` | `Rad` | raw multiplication |
| `TypedMath.wmul(Wad, WadFactor)` | `Wad` | amount scaled by factor |
| `Wad.wmul(WadFactor)` | `Wad` | amount scaled by factor |
| `TypedMath.wmul(WadFactor, Wad)` | `Wad` | amount scaled by factor |
| `WadFactor.wmul(Wad)` | `Wad` | amount scaled by factor |
| `TypedMath.wmul(WadFactor, WadFactor)` | `WadFactor` | Maker `wmul` formula |
| `WadFactor.wmul(WadFactor)` | `WadFactor` | Maker `wmul` formula |
| `TypedMath.wmulDown(Wad, WadFactor)` | `Wad` | amount scaled by factor, rounded down |
| `Wad.wmulDown(WadFactor)` | `Wad` | amount scaled by factor, rounded down |
| `TypedMath.wmulDown(WadFactor, Wad)` | `Wad` | amount scaled by factor, rounded down |
| `WadFactor.wmulDown(Wad)` | `Wad` | amount scaled by factor, rounded down |
| `WadFactor * WadFactor` | `WadFactor` | `(x * y) / WAD` |
| `TypedMath.wmulDown(WadFactor, WadFactor)` | `WadFactor` | `(x * y) / WAD` |
| `WadFactor.wmulDown(WadFactor)` | `WadFactor` | `(x * y) / WAD` |
| `TypedMath.rmul(Ray, Ray)` | `Ray` | Maker `rmul` |
| `Ray.rmul(Ray)` | `Ray` | Maker `rmul` |
| `Ray * Ray` | `Ray` | `(x * y) / RAY` |
| `TypedMath.rmulDown(Ray, Ray)` | `Ray` | `(x * y) / RAY` |
| `Ray.rmulDown(Ray)` | `Ray` | `(x * y) / RAY` |
| `TypedMath.div(Rad, Ray)` | `Wad` | raw division |
| `Rad.div(Ray)` | `Wad` | raw division |
| `TypedMath.div(Rad, Wad)` | `Ray` | raw division |
| `Rad.div(Wad)` | `Ray` | raw division |
| `TypedMath.wdiv(Wad, Wad)` | `WadFactor` | quantity ratio |
| `Wad.wdiv(Wad)` | `WadFactor` | quantity ratio |
| `TypedMath.wdiv(Wad, WadFactor)` | `Wad` | amount divided by factor |
| `Wad.wdiv(WadFactor)` | `Wad` | amount divided by factor |
| `TypedMath.wdiv(WadFactor, WadFactor)` | `WadFactor` | Maker `wdiv` formula |
| `WadFactor.wdiv(WadFactor)` | `WadFactor` | Maker `wdiv` formula |
| `TypedMath.wdivDown(Wad, Wad)` | `WadFactor` | quantity ratio, rounded down |
| `Wad.wdivDown(Wad)` | `WadFactor` | quantity ratio, rounded down |
| `TypedMath.wdivDown(Wad, WadFactor)` | `Wad` | amount divided by factor, rounded down |
| `Wad.wdivDown(WadFactor)` | `Wad` | amount divided by factor, rounded down |
| `WadFactor / WadFactor` | `WadFactor` | `(x * WAD) / y` |
| `TypedMath.wdivDown(WadFactor, WadFactor)` | `WadFactor` | `(x * WAD) / y` |
| `WadFactor.wdivDown(WadFactor)` | `WadFactor` | `(x * WAD) / y` |
| `TypedMath.wdivMod(Wad, Wad)` | `uint256` | raw quantity-ratio remainder |
| `Wad.wdivMod(Wad)` | `uint256` | raw quantity-ratio remainder |
| `TypedMath.wdivMod(WadFactor, WadFactor)` | `uint256` | raw factor-ratio remainder |
| `WadFactor.wdivMod(WadFactor)` | `uint256` | raw factor-ratio remainder |
| `TypedMath.rdiv(Ray, Ray)` | `Ray` | Maker `rdiv` |
| `Ray.rdiv(Ray)` | `Ray` | Maker `rdiv` |
| `Ray / Ray` | `Ray` | `(x * RAY) / y` |
| `TypedMath.rdivDown(Ray, Ray)` | `Ray` | `(x * RAY) / y` |
| `Ray.rdivDown(Ray)` | `Ray` | `(x * RAY) / y` |
| `TypedMath.rdivMod(Ray, Ray)` | `uint256` | raw ray-ratio remainder |
| `Ray.rdivMod(Ray)` | `uint256` | raw ray-ratio remainder |
| `TypedMath.divUp(Rad, Ray)` | `Wad` | `ceil(rad / ray)` |
| `Rad.divUp(Ray)` | `Wad` | `ceil(rad / ray)` |
| `TypedMath.divUp(Rad, Wad)` | `Ray` | `ceil(rad / wad)` |
| `Rad.divUp(Wad)` | `Ray` | `ceil(rad / wad)` |
| `TypedMath.wdivUp(Wad, Wad)` | `WadFactor` | quantity ratio, rounded up |
| `Wad.wdivUp(Wad)` | `WadFactor` | quantity ratio, rounded up |
| `TypedMath.wdivUp(Wad, WadFactor)` | `Wad` | amount divided by factor, rounded up |
| `Wad.wdivUp(WadFactor)` | `Wad` | amount divided by factor, rounded up |
| `TypedMath.wdivUp(WadFactor, WadFactor)` | `WadFactor` | factor ratio, rounded up |
| `WadFactor.wdivUp(WadFactor)` | `WadFactor` | factor ratio, rounded up |
| `TypedMath.rdivUp(Ray, Ray)` | `Ray` | `ceil((x * RAY) / y)` |
| `Ray.rdivUp(Ray)` | `Ray` | `ceil((x * RAY) / y)` |
| `TypedMath.min(Wad, Wad)` | `Wad` | lower raw value |
| `Wad.min(Wad)` | `Wad` | lower raw value |
| `TypedMath.min(WadFactor, WadFactor)` | `WadFactor` | lower raw value |
| `WadFactor.min(WadFactor)` | `WadFactor` | lower raw value |
| `TypedMath.min(Ray, Ray)` | `Ray` | lower raw value |
| `Ray.min(Ray)` | `Ray` | lower raw value |
| `TypedMath.min(Rad, Rad)` | `Rad` | lower raw value |
| `Rad.min(Rad)` | `Rad` | lower raw value |
| `TypedMath.max(Wad, Wad)` | `Wad` | higher raw value |
| `Wad.max(Wad)` | `Wad` | higher raw value |
| `TypedMath.max(WadFactor, WadFactor)` | `WadFactor` | higher raw value |
| `WadFactor.max(WadFactor)` | `WadFactor` | higher raw value |
| `TypedMath.max(Ray, Ray)` | `Ray` | higher raw value |
| `Ray.max(Ray)` | `Ray` | higher raw value |
| `TypedMath.max(Rad, Rad)` | `Rad` | higher raw value |
| `Rad.max(Rad)` | `Rad` | higher raw value |
| `TypedMath.pctToWadFactor(5)` | `WadFactor` | 5% |
| `TypedMath.bpsToWadFactor(1_00)` | `WadFactor` | 1%, using two-decimal bps notation |

## Conversions

Widening conversions multiply by the scale difference and are exact:

```solidity
Wad oneWad = TypedMath.toWad(1); // raw 1e18
Ray oneRay = TypedMath.toRay(1); // raw 1e27
Rad oneRad = TypedMath.toRad(1); // raw 1e45

Ray ray = TypedMath.toRay(Wad.wrap(2e18)); // raw 2e27
Rad radFromWad = TypedMath.toRad(Wad.wrap(2e18)); // raw 2e45
Rad radFromRay = TypedMath.toRad(Ray.wrap(2e27)); // raw 2e45

WadFactor oneFactor = TypedMath.toWadFactor(1); // raw 1e18, 100%
WadFactor fivePct = TypedMath.pctToWadFactor(5); // raw 0.05e18
WadFactor onePct = TypedMath.bpsToWadFactor(1_00); // raw 0.01e18
WadFactor semanticFactor = TypedMath.toWadFactor(Wad.wrap(1.05e18)); // preserves raw value
Wad semanticWad = TypedMath.toWad(semanticFactor); // preserves raw value
```

Narrowing conversions are exact by default and revert with `PrecisionLoss` when precision would be lost:

```solidity
Wad wad = TypedMath.toWad(Ray.wrap(2e27)); // raw 2e18
Wad lossy = TypedMath.toWad(Ray.wrap(1e9 + 1)); // reverts
```

Use truncation helpers when unsigned precision loss is intentional:

```solidity
Wad wad = TypedMath.truncWad(Ray.wrap(1e9 + 1)); // raw 1
Wad wadFromRad = TypedMath.truncWad(Rad.wrap(1e27 + 1)); // raw 1
Ray ray = TypedMath.truncRay(Rad.wrap(1e18 + 1)); // raw 1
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
halmos
halmos --config halmos.strict.toml
```

`halmos.toml` pins the default symbolic lane to `TypedMathHalmos` and prints
statistics. `halmos.strict.toml` pins the strict arithmetic-panic lane to the
full-width and boundary properties.

Format Solidity:

```sh
forge fmt
```
