# Wad

`Wad` is an unsigned user-facing quantity scaled by `10**18`. It is implemented
in `src/internal/WadMath.sol` and exposed through the `TypedMath` facade and global
member-style helpers.

## Operators

| Expression | Result | Semantics |
| --- | --- | --- |
| `x + y` | `Wad` | checked raw addition |
| `x - y` | `Wad` | checked raw subtraction |
| `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw comparison |

`Wad * Wad` and `Wad / Wad` are intentionally not operators. Quantity ratios
use `wdiv`, and amount scaling uses `WadFactor`.

## Wad Helpers

| Helper | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `add(Wad)` | `Wad` | `x + y` | exact |
| `sub(Wad)` | `Wad` | `x - y` | exact |
| `wmul(WadFactor)` | `Wad` | `(x * factor + WAD / 2) / WAD` | half up |
| `wmulDown(WadFactor)` | `Wad` | `(x * factor) / WAD` | down |
| `wdiv(Wad)` | `WadFactor` | `(x * WAD + y / 2) / y` | half up |
| `wdivDown(Wad)` | `WadFactor` | `(x * WAD) / y` | down |
| `wdivUp(Wad)` | `WadFactor` | `ceil((x * WAD) / y)` | up |
| `wdivDownMod(Wad)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `wdiv(WadFactor)` | `Wad` | `(x * WAD + factor / 2) / factor` | half up |
| `wdivDown(WadFactor)` | `Wad` | `(x * WAD) / factor` | down |
| `wdivUp(WadFactor)` | `Wad` | `ceil((x * WAD) / factor)` | up |
| `min(Wad)` | `Wad` | lower raw value | exact |
| `max(Wad)` | `Wad` | higher raw value | exact |

`wdivDownMod(Wad)` pairs with `wdivDown(Wad)`, not half-up `wdiv(Wad)`, and
returns a raw `uint256` residue.

Every helper is available as `TypedMath.helper(...)` and as a member where the
first argument is a `Wad`.

## Cross-Type Helpers On Wad

| Helper | Result | Formula |
| --- | --- | --- |
| `mul(Ray)` | `Rad` | `wad * ray` |
| `toRay()` | `Ray` | `wad * 10**9` |
| `toRad()` | `Rad` | `wad * 10**27` |
| `asWadFactor()` | `WadFactor` | raw-preserving semantic cast |

`asWadFactor()` reinterprets the raw wad amount as a wad-scale factor without
rescaling. It is not a unit conversion.

Examples:

```solidity
Wad amount = Wad.wrap(150e18);
WadFactor fee = TypedMath.bpsToWadFactor(50);

Wad charged = amount.wmul(fee);
WadFactor ratio = amount.wdiv(Wad.wrap(100e18));
Rad debt = amount.mul(Ray.wrap(1.05e27));
```
