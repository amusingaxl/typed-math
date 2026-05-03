# Typed Math

Typed Math is a Solidity library for MakerDAO-style fixed-point units:

- `Wad`: unsigned 18-decimal fixed point, scaled by `10**18`
- `Ray`: unsigned 27-decimal fixed point, scaled by `10**27`
- `Rad`: unsigned 45-decimal fixed point, scaled by `10**45`
- `SignedWad`, `SignedRay`, `SignedRad`: signed variants backed by `int256`

The library uses Solidity user-defined value types and operator overloads so the compiler catches accidental unit mixing.

## Installation

This repository is a Foundry package. Add it as a dependency with your preferred Foundry workflow, then import the types and helpers you need:

```solidity
import {
    Wad,
    Ray,
    Rad,
    SignedWad,
    SignedRay,
    SignedRad,
    TypedMath,
    toRay,
    toWad,
    toSignedWad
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

Ray rayProduct = TypedMath.mul(Ray.wrap(2e27), Ray.wrap(3e27));
Rad radTotal = TypedMath.add(Rad.wrap(1e45), Rad.wrap(2e45));
```

And through member-style helpers:

```solidity
Wad total = Wad.wrap(1e18).add(Wad.wrap(2e18));
Wad product = Wad.wrap(2e18).mul(Wad.wrap(3e18));
Wad ratio = Wad.wrap(1e18).div(Wad.wrap(2e18));

Ray rayProduct = Ray.wrap(2e27).mul(Ray.wrap(3e27));
Rad radTotal = Rad.wrap(1e45).add(Rad.wrap(2e45));
```

`Wad * Wad` and `Wad / Wad` use MakerDAO half-up rounding. `Ray * Ray` and `Ray / Ray` do the same at ray scale.
The full normative behavior table lives in [docs/SEMANTICS.md](docs/SEMANTICS.md).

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

Wad alsoWad = six.div(three); // 2e18
Ray alsoRay = six.div(wad);   // 3e27
```

Signed units have the same shape:

```solidity
SignedWad wad = SignedWad.wrap(2e18);
SignedRay ray = SignedRay.wrap(-3e27);
SignedRad a = TypedMath.mul(wad, ray); // -6e45
SignedRad b = wad.mul(ray);            // -6e45

SignedRay result = TypedMath.div(a, wad); // -3e27
SignedRay alsoResult = a.div(wad);        // -3e27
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
| `Wad.add(Wad)` | `Wad` | checked integer addition |
| `Wad.sub(Wad)` | `Wad` | checked integer subtraction |
| `Wad.mul(Wad)` | `Wad` | Maker `wmul` |
| `Wad.div(Wad)` | `Wad` | Maker `wdiv` |
| `Ray * Ray` | `Ray` | Maker `rmul`: `(x * y + RAY / 2) / RAY` |
| `Ray / Ray` | `Ray` | Maker `rdiv`: `(x * RAY + y / 2) / y` |
| `TypedMath.add(Ray, Ray)` | `Ray` | checked integer addition |
| `TypedMath.sub(Ray, Ray)` | `Ray` | checked integer subtraction |
| `TypedMath.mul(Ray, Ray)` | `Ray` | Maker `rmul` |
| `TypedMath.div(Ray, Ray)` | `Ray` | Maker `rdiv` |
| `Ray.add(Ray)` | `Ray` | checked integer addition |
| `Ray.sub(Ray)` | `Ray` | checked integer subtraction |
| `Ray.mul(Ray)` | `Ray` | Maker `rmul` |
| `Ray.div(Ray)` | `Ray` | Maker `rdiv` |
| `TypedMath.add(Rad, Rad)` | `Rad` | checked integer addition |
| `TypedMath.sub(Rad, Rad)` | `Rad` | checked integer subtraction |
| `Rad.add(Rad)` | `Rad` | checked integer addition |
| `Rad.sub(Rad)` | `Rad` | checked integer subtraction |
| `TypedMath.mul(Wad, Ray)` | `Rad` | raw multiplication |
| `TypedMath.mul(Ray, Wad)` | `Rad` | raw multiplication |
| `TypedMath.div(Rad, Ray)` | `Wad` | raw division |
| `TypedMath.div(Rad, Wad)` | `Ray` | raw division |
| `Wad.mul(Ray)` | `Rad` | raw multiplication |
| `Ray.mul(Wad)` | `Rad` | raw multiplication |
| `Rad.div(Ray)` | `Wad` | raw division |
| `Rad.div(Wad)` | `Ray` | raw division |

Signed wad/ray fixed-point multiplication and division round half away from zero. Signed cross-unit `mul` and `div` use the same dimensional rules as unsigned units.

## Conversions

Widening conversions multiply by the scale difference and are exact:

```solidity
Ray ray = toRay(Wad.wrap(2e18)); // 2e27
Rad radFromWad = toRad(Wad.wrap(2e18)); // 2e45
Rad radFromRay = toRad(Ray.wrap(2e27)); // 2e45
```

Narrowing conversions are exact by default and revert with `PrecisionLoss` when precision would be lost:

```solidity
Wad wad = toWad(Ray.wrap(2e27)); // ok
Wad lossy = toWad(Ray.wrap(1e9 + 1)); // reverts
```

Use floor helpers when unsigned truncation is intentional:

```solidity
Wad wad = floorWad(Ray.wrap(1e9 + 1)); // 1
Ray ray = floorRay(Rad.wrap(1e18 + 1)); // 1
Wad wadFromRad = floorWad(Rad.wrap(1e27 + 1)); // 1
```

Signed truncation helpers truncate toward zero:

```solidity
SignedWad x = truncSignedWad(SignedRay.wrap(-(1e9 + 1))); // -1
```

## Signed and Unsigned Boundaries

Signed and unsigned conversions are explicit:

```solidity
Wad wad = Wad.wrap(2e18);
SignedWad signedWad = toSignedWad(wad);
Wad roundTrip = toWad(signedWad);
```

Unsigned-to-signed conversion reverts with `UnsignedToSignedOverflow` if the raw unsigned value is greater than `int256.max`. Signed-to-unsigned conversion reverts with `NegativeToUnsigned` if the raw signed value is negative.

Equivalent helpers exist for ray and rad:

```solidity
SignedRay sr = toSignedRay(Ray.wrap(1e27));
Ray r = toRay(sr);

SignedRad sd = toSignedRad(Rad.wrap(1e45));
Rad d = toRad(sd);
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
| `NegativeToUnsigned()` | A signed value was negative during conversion to an unsigned unit. |
| `UnsignedToSignedOverflow()` | An unsigned raw value exceeded `int256.max` during conversion to a signed unit. |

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

Format Solidity:

```sh
forge fmt
```
