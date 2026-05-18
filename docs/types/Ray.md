# Ray

`Ray` is an unsigned rate, index, or price factor scaled by `10**27`. It is the
usual Maker/Sky unit for accumulated rates and oracle-style factors.

## Operators

| Expression | Result | Semantics |
| --- | --- | --- |
| `x + y` | `Ray` | checked raw addition |
| `x - y` | `Ray` | checked raw subtraction |
| `x * y` | `Ray` | `rmulDown`, `(x * y) / RAY` |
| `x / y` | `Ray` | `rdivDown`, `(x * RAY) / y` |
| `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw comparison |

Operator multiplication and division round down. Use named `rmul` and `rdiv`
for DS-Math half-up rounding.

## Ray Helpers

| Helper | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `add(Ray)` | `Ray` | `x + y` | exact |
| `sub(Ray)` | `Ray` | `x - y` | exact |
| `rmul(Ray)` | `Ray` | `(x * y + RAY / 2) / RAY` | half up |
| `rmulDown(Ray)` | `Ray` | `(x * y) / RAY` | down |
| `rdiv(Ray)` | `Ray` | `(x * RAY + y / 2) / y` | half up |
| `rdivDown(Ray)` | `Ray` | `(x * RAY) / y` | down |
| `rdivUp(Ray)` | `Ray` | `ceil((x * RAY) / y)` | up |
| `rdivDownMod(Ray)` | `uint256` | `(x * RAY) % y` | raw remainder |
| `min(Ray)` | `Ray` | lower raw value | exact |
| `max(Ray)` | `Ray` | higher raw value | exact |

`rdivDownMod(Ray)` pairs with `rdivDown(Ray)` or `/`, not half-up
`rdiv(Ray)`, and returns a raw `uint256` residue.

## Cross-Type Helpers On Ray

| Helper | Result | Formula |
| --- | --- | --- |
| `mul(Wad)` | `Rad` | `ray * wad` |
| `toWad()` | `Wad` | exact `ray / 10**9`; reverts on precision loss |
| `truncWad()` | `Wad` | `ray / 10**9` |
| `toRad()` | `Rad` | `ray * 10**18` |

Examples:

```solidity
Ray rate = Ray.wrap(1.05e27);
Ray next = rate.rmul(Ray.wrap(1.01e27));
Rad debt = rate.mul(Wad.wrap(100e18));
```
