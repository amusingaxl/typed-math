# Delta Extension

`TypedMathDelta.sol` is an opt-in extension for Vat-style signed changes
applied to unsigned Typed Math state. It does not define full signed balances.

## Delta Types

| Type | Underlying type | Scale | Meaning |
| --- | --- | --- | --- |
| `WadDelta` | `int256` | `10**18` | signed change applied to `Wad` state |
| `RayDelta` | `int256` | `10**27` | signed change applied to `Ray` state |
| `RadDelta` | `int256` | `10**45` | signed change applied to `Rad` state |

## Helpers

Namespaced helpers are available through `TypedMathDelta`. Member-style helpers
are opt-in through local `using` declarations.

| Helper | Optional member form | Result | Semantics |
| --- | --- | --- | --- |
| `add(Wad, WadDelta)` | `wad.addDelta(WadDelta)` | `Wad` | apply signed wad delta |
| `sub(Wad, WadDelta)` | `wad.subDelta(WadDelta)` | `Wad` | subtract signed wad delta |
| `add(Ray, RayDelta)` | `ray.addDelta(RayDelta)` | `Ray` | apply signed ray delta |
| `sub(Ray, RayDelta)` | `ray.subDelta(RayDelta)` | `Ray` | subtract signed ray delta |
| `add(Rad, RadDelta)` | `rad.addDelta(RadDelta)` | `Rad` | apply signed rad delta |
| `sub(Rad, RadDelta)` | `rad.subDelta(RadDelta)` | `Rad` | subtract signed rad delta |
| `mul(Ray, WadDelta)` | `ray.mulDelta(WadDelta)` | `RadDelta` | raw `ray * wadDelta` |
| `mul(Wad, RayDelta)` | `wad.mulDelta(RayDelta)` | `RadDelta` | raw `wad * rayDelta` |

## Usage

```solidity
import {Rad, Ray, Wad} from "typed-math/src/TypedMath.sol";
import {RadDelta, RayDelta, TypedMathDelta, WadDelta, WadDeltaMath} from "typed-math/src/TypedMathDelta.sol";

using WadDeltaMath for Wad;

Wad ink = Wad.wrap(5e18).addDelta(WadDelta.wrap(-1e18));
RadDelta dtab = TypedMathDelta.mul(Ray.wrap(2e27), WadDelta.wrap(3e18));
```

No raw `int256` overloads are exposed. Wrap signed call parameters explicitly at
the boundary.

## Bounds

Applying a delta to unsigned state uses Solidity checked arithmetic. Underflow
and overflow revert with Solidity arithmetic panics.

Signed products revert with `SignedOverflow()` when the result cannot fit in
`int256`. `type(int256).min` is handled as a valid negative delta magnitude
where the final signed result is representable.
