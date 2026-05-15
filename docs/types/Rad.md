# Rad

`Rad` is an unsigned internal accounting quantity scaled by `10**45`. In
Maker-style systems it is normally the product of a wad quantity and a ray rate
or price factor.

## Operators

| Expression | Result | Semantics |
| --- | --- | --- |
| `x + y` | `Rad` | checked raw addition |
| `x - y` | `Rad` | checked raw subtraction |
| `==`, `!=`, `<`, `<=`, `>`, `>=` | `bool` | raw comparison |

`Rad * Rad`, `Rad / Rad`, and `Rad.div(Rad)` are intentionally excluded.

## Rad Helpers

| Helper | Result | Formula | Rounding |
| --- | --- | --- | --- |
| `add(Rad)` | `Rad` | `x + y` | exact |
| `sub(Rad)` | `Rad` | `x - y` | exact |
| `div(Ray)` | `Wad` | `rad / ray` | down |
| `divUp(Ray)` | `Wad` | `ceil(rad / ray)` | up |
| `div(Wad)` | `Ray` | `rad / wad` | down |
| `divUp(Wad)` | `Ray` | `ceil(rad / wad)` | up |
| `min(Rad)` | `Rad` | lower raw value | exact |
| `max(Rad)` | `Rad` | higher raw value | exact |

## Conversions

| Helper | Result | Formula | Behavior |
| --- | --- | --- | --- |
| `toWad()` | `Wad` | `rad / 10**27` | exact, reverts on precision loss |
| `truncWad()` | `Wad` | `rad / 10**27` | truncates toward zero |
| `toRay()` | `Ray` | `rad / 10**18` | exact, reverts on precision loss |
| `truncRay()` | `Ray` | `rad / 10**18` | truncates toward zero |

Examples:

```solidity
Rad debt = Wad.wrap(100e18).mul(Ray.wrap(1.05e27));
Wad normalized = debt.div(Ray.wrap(1.05e27));
Wad normalizedUp = debt.divUp(Ray.wrap(1.05e27));
```
