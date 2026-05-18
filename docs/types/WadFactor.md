# WadFactor

`WadFactor` is an unsigned dimensionless multiplier or ratio scaled by
`10**18`. It has the same scale as `Wad`, but a different dimension.

## Operators

| Expression | Result | Semantics |
| --- | --- | --- |
| `x + y` | `WadFactor` | checked raw addition |
| `x - y` | `WadFactor` | checked raw subtraction |
| `x * y` | `WadFactor` | `wmulDown`, `(x * y) / WAD` |
| `x / y` | `WadFactor` | `wdivDown`, `(x * WAD) / y` |
| `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw comparison |

Operator multiplication and division round down. Use named `wmul` and `wdiv`
when DS-Math half-up rounding is required.

## Factor Helpers

| Helper | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `add(WadFactor)` | `WadFactor` | `x + y` | exact |
| `sub(WadFactor)` | `WadFactor` | `x - y` | exact |
| `wmul(WadFactor)` | `WadFactor` | `(x * y + WAD / 2) / WAD` | half up |
| `wmulDown(WadFactor)` | `WadFactor` | `(x * y) / WAD` | down |
| `wdiv(WadFactor)` | `WadFactor` | `(x * WAD + y / 2) / y` | half up |
| `wdivDown(WadFactor)` | `WadFactor` | `(x * WAD) / y` | down |
| `wdivUp(WadFactor)` | `WadFactor` | `ceil((x * WAD) / y)` | up |
| `wdivDownMod(WadFactor)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `min(WadFactor)` | `WadFactor` | lower raw value | exact |
| `max(WadFactor)` | `WadFactor` | higher raw value | exact |

`wdivDownMod(WadFactor)` pairs with `wdivDown(WadFactor)` or `/`, not half-up
`wdiv(WadFactor)`, and returns a raw `uint256` residue.

## Amount Scaling

| Helper | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `wmul(Wad)` | `Wad` | `(factor * wad + WAD / 2) / WAD` | half up |
| `wmulDown(Wad)` | `Wad` | `(factor * wad) / WAD` | down |
| `asWad()` | `Wad` | raw-preserving semantic cast | exact |

`asWad()` reinterprets the raw wad-scale factor as a wad amount without
rescaling. It is not a unit conversion.

## Constructors

| Helper | Result | Meaning |
| --- | --- | --- |
| `toWadFactor(uint256 x)` | `WadFactor` | `x * WAD`; `1` means 100% |
| `toWadFactor(num, den)` | `WadFactor` | fraction rounded half up |
| `asWadFactor(Wad)` | `WadFactor` | raw-preserving semantic cast |
| `pctToWadFactor(5)` | `WadFactor` | 5% |
| `bpsToWadFactor(1_00)` | `WadFactor` | 1%, using two-decimal bps notation |
| `bpsToWadFactor(100_00)` | `WadFactor` | 100%, using two-decimal bps notation |

Examples:

```solidity
WadFactor fee = TypedMath.bpsToWadFactor(50); // 0.50%
WadFactor penalty = TypedMath.pctToWadFactor(5); // 5%
WadFactor combined = fee + penalty;

Wad amount = Wad.wrap(100e18);
Wad charged = fee.wmul(amount);
```
