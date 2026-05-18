# Operation Matrix

This page is the single reference table for the public Typed Math API. The
type-specific pages remain the best entry point when working from one value
type, while this page is optimized for scanning every available semantic.

Unless noted otherwise, each helper is available both as `TypedMath.helper(...)`
and as a member-style helper on the first argument.

## Operators

Operators are intentionally same-type only. Mixed-unit operations use named
helpers because Solidity operator overloading cannot express every desired
cross-unit result.

| Expression | Result | Semantics | Rounding |
| --- | --- | --- | --- |
| `Wad + Wad` | `Wad` | checked raw addition | exact |
| `Wad - Wad` | `Wad` | checked raw subtraction | exact |
| `Wad` comparisons | `bool` | raw comparison | exact |
| `WadFactor + WadFactor` | `WadFactor` | checked raw addition | exact |
| `WadFactor - WadFactor` | `WadFactor` | checked raw subtraction | exact |
| `WadFactor * WadFactor` | `WadFactor` | `(x * y) / WAD` | down |
| `WadFactor / WadFactor` | `WadFactor` | `(x * WAD) / y` | down |
| `WadFactor` comparisons | `bool` | raw comparison | exact |
| `Ray + Ray` | `Ray` | checked raw addition | exact |
| `Ray - Ray` | `Ray` | checked raw subtraction | exact |
| `Ray * Ray` | `Ray` | `(x * y) / RAY` | down |
| `Ray / Ray` | `Ray` | `(x * RAY) / y` | down |
| `Ray` comparisons | `bool` | raw comparison | exact |
| `Rad + Rad` | `Rad` | checked raw addition | exact |
| `Rad - Rad` | `Rad` | checked raw subtraction | exact |
| `Rad` comparisons | `bool` | raw comparison | exact |

## Addition And Subtraction

| Helper | Member form | Result | Semantics | Rounding |
| --- | --- | --- | --- | --- |
| `add(Wad, Wad)` | `wad.add(Wad)` | `Wad` | `x + y` | exact |
| `add(WadFactor, WadFactor)` | `factor.add(WadFactor)` | `WadFactor` | `x + y` | exact |
| `add(Ray, Ray)` | `ray.add(Ray)` | `Ray` | `x + y` | exact |
| `add(Rad, Rad)` | `rad.add(Rad)` | `Rad` | `x + y` | exact |
| `sub(Wad, Wad)` | `wad.sub(Wad)` | `Wad` | `x - y` | exact |
| `sub(WadFactor, WadFactor)` | `factor.sub(WadFactor)` | `WadFactor` | `x - y` | exact |
| `sub(Ray, Ray)` | `ray.sub(Ray)` | `Ray` | `x - y` | exact |
| `sub(Rad, Rad)` | `rad.sub(Rad)` | `Rad` | `x - y` | exact |

## Multiplication

| Helper | Member form | Result | Semantics | Rounding |
| --- | --- | --- | --- | --- |
| `mul(Wad, Ray)` | `wad.mul(Ray)` | `Rad` | `wad * ray` | exact |
| `mul(Ray, Wad)` | `ray.mul(Wad)` | `Rad` | `ray * wad` | exact |
| `wmul(Wad, WadFactor)` | `wad.wmul(WadFactor)` | `Wad` | `(x * factor + WAD / 2) / WAD` | half up |
| `wmul(WadFactor, Wad)` | `factor.wmul(Wad)` | `Wad` | `(factor * wad + WAD / 2) / WAD` | half up |
| `wmul(WadFactor, WadFactor)` | `factor.wmul(WadFactor)` | `WadFactor` | `(x * y + WAD / 2) / WAD` | half up |
| `wmulDown(Wad, WadFactor)` | `wad.wmulDown(WadFactor)` | `Wad` | `(x * factor) / WAD` | down |
| `wmulDown(WadFactor, Wad)` | `factor.wmulDown(Wad)` | `Wad` | `(factor * wad) / WAD` | down |
| `wmulDown(WadFactor, WadFactor)` | `factor.wmulDown(WadFactor)` | `WadFactor` | `(x * y) / WAD` | down |
| `rmul(Ray, Ray)` | `ray.rmul(Ray)` | `Ray` | `(x * y + RAY / 2) / RAY` | half up |
| `rmulDown(Ray, Ray)` | `ray.rmulDown(Ray)` | `Ray` | `(x * y) / RAY` | down |

## Division

`wdivDownMod` and `rdivDownMod` return the raw remainder of the scaled
numerator. They are named after the down-rounded quotient they pair with and
are provided as named helpers instead of `%` because the remainder is not a
normalized fixed-point value. Do not wrap these residues as `Wad`,
`WadFactor`, or `Ray`.

| Helper | Member form | Result | Semantics | Rounding |
| --- | --- | --- | --- | --- |
| `div(Rad, Ray)` | `rad.div(Ray)` | `Wad` | `rad / ray` | down |
| `div(Rad, Wad)` | `rad.div(Wad)` | `Ray` | `rad / wad` | down |
| `divUp(Rad, Ray)` | `rad.divUp(Ray)` | `Wad` | `ceil(rad / ray)` | up |
| `divUp(Rad, Wad)` | `rad.divUp(Wad)` | `Ray` | `ceil(rad / wad)` | up |
| `wdiv(Wad, Wad)` | `wad.wdiv(Wad)` | `WadFactor` | `(x * WAD + y / 2) / y` | half up |
| `wdiv(Wad, WadFactor)` | `wad.wdiv(WadFactor)` | `Wad` | `(x * WAD + factor / 2) / factor` | half up |
| `wdiv(WadFactor, WadFactor)` | `factor.wdiv(WadFactor)` | `WadFactor` | `(x * WAD + y / 2) / y` | half up |
| `wdivDown(Wad, Wad)` | `wad.wdivDown(Wad)` | `WadFactor` | `(x * WAD) / y` | down |
| `wdivDown(Wad, WadFactor)` | `wad.wdivDown(WadFactor)` | `Wad` | `(x * WAD) / factor` | down |
| `wdivDown(WadFactor, WadFactor)` | `factor.wdivDown(WadFactor)` | `WadFactor` | `(x * WAD) / y` | down |
| `wdivDownMod(Wad, Wad)` | `wad.wdivDownMod(Wad)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `wdivDownMod(WadFactor, WadFactor)` | `factor.wdivDownMod(WadFactor)` | `uint256` | `(x * WAD) % y` | raw remainder |
| `wdivUp(Wad, Wad)` | `wad.wdivUp(Wad)` | `WadFactor` | `ceil((x * WAD) / y)` | up |
| `wdivUp(Wad, WadFactor)` | `wad.wdivUp(WadFactor)` | `Wad` | `ceil((x * WAD) / factor)` | up |
| `wdivUp(WadFactor, WadFactor)` | `factor.wdivUp(WadFactor)` | `WadFactor` | `ceil((x * WAD) / y)` | up |
| `rdiv(Ray, Ray)` | `ray.rdiv(Ray)` | `Ray` | `(x * RAY + y / 2) / y` | half up |
| `rdivDown(Ray, Ray)` | `ray.rdivDown(Ray)` | `Ray` | `(x * RAY) / y` | down |
| `rdivDownMod(Ray, Ray)` | `ray.rdivDownMod(Ray)` | `uint256` | `(x * RAY) % y` | raw remainder |
| `rdivUp(Ray, Ray)` | `ray.rdivUp(Ray)` | `Ray` | `ceil((x * RAY) / y)` | up |

`wdiv(Wad, Wad)` forms a quantity ratio and returns `WadFactor`.
`wdiv(Wad, WadFactor)` divides a quantity by a factor and returns `Wad`.
For equal raw denominator values, both overloads compute the same numeric
quotient. The overloads are kept because the type difference records different
business semantics: ratio formation versus amount divided by a factor. Use
explicit intermediate variables in economic formulas when those dimensions
matter.

For down division plus mod:

```text
N = x * SCALE
q = wdivDown(x, y) or rdivDown(x, y)
r = wdivDownMod(x, y) or rdivDownMod(x, y)
N == y * q + r
r < y
```

The reconstruction identity does not apply to half-up `wdiv` or `rdiv`
quotients at rounding boundaries.

## Conversions And Constructors

Raw integer constructors multiply by the target scale. Exact narrowing
conversions revert with `PrecisionLoss()` if the raw source value is not
divisible by the scale difference.

| Helper | Member form | Result | Semantics | Behavior |
| --- | --- | --- | --- | --- |
| `toWad(uint256)` | n/a | `Wad` | `x * WAD` | checked |
| `toWad(Ray)` | `ray.toWad()` | `Wad` | `ray / 10**9` | exact narrowing |
| `toWad(Rad)` | `rad.toWad()` | `Wad` | `rad / 10**27` | exact narrowing |
| `asWad(WadFactor)` | `factor.asWad()` | `Wad` | raw-preserving semantic cast | exact |
| `toRay(uint256)` | n/a | `Ray` | `x * RAY` | checked |
| `toRay(Wad)` | `wad.toRay()` | `Ray` | `wad * 10**9` | checked widening |
| `toRay(Rad)` | `rad.toRay()` | `Ray` | `rad / 10**18` | exact narrowing |
| `toRad(uint256)` | n/a | `Rad` | `x * RAD` | checked |
| `toRad(Wad)` | `wad.toRad()` | `Rad` | `wad * 10**27` | checked widening |
| `toRad(Ray)` | `ray.toRad()` | `Rad` | `ray * 10**18` | checked widening |
| `truncWad(Ray)` | `ray.truncWad()` | `Wad` | `ray / 10**9` | down |
| `truncWad(Rad)` | `rad.truncWad()` | `Wad` | `rad / 10**27` | down |
| `truncRay(Rad)` | `rad.truncRay()` | `Ray` | `rad / 10**18` | down |
| `toWadFactor(uint256)` | n/a | `WadFactor` | `x * WAD`; `1` means 100% | checked |
| `toWadFactor(uint256, uint256)` | n/a | `WadFactor` | `(num * WAD + den / 2) / den` | half up |
| `asWadFactor(Wad)` | `wad.asWadFactor()` | `WadFactor` | raw-preserving semantic cast | exact |
| `pctToWadFactor(uint256)` | n/a | `WadFactor` | `toWadFactor(pct, 100)` | half up |
| `bpsToWadFactor(uint256)` | n/a | `WadFactor` | `toWadFactor(bps, 100_00)` | half up |

When writing raw basis points, use two-decimal notation: `100_00` means 100%,
`1_00` means 1%, and `50` means 0.50%.

`asWad` and `asWadFactor` are raw-preserving semantic casts, not scale
conversions. They are intentionally named `as*` so call sites are visibly
reinterpreting a wad-scale raw value across the amount/factor dimension.

## Comparators

Comparators are raw-value helpers and are included for member-style
completeness.

| Helper | Member form | Result | Semantics |
| --- | --- | --- | --- |
| `min(Wad, Wad)` | `wad.min(Wad)` | `Wad` | lower raw value |
| `min(WadFactor, WadFactor)` | `factor.min(WadFactor)` | `WadFactor` | lower raw value |
| `min(Ray, Ray)` | `ray.min(Ray)` | `Ray` | lower raw value |
| `min(Rad, Rad)` | `rad.min(Rad)` | `Rad` | lower raw value |
| `max(Wad, Wad)` | `wad.max(Wad)` | `Wad` | higher raw value |
| `max(WadFactor, WadFactor)` | `factor.max(WadFactor)` | `WadFactor` | higher raw value |
| `max(Ray, Ray)` | `ray.max(Ray)` | `Ray` | higher raw value |
| `max(Rad, Rad)` | `rad.max(Rad)` | `Rad` | higher raw value |

## Delta Extension

`TypedMathDelta.sol` is an opt-in extension for applying signed deltas to
unsigned state. Member-style helpers require local `using` declarations; no
global delta bindings are installed by `TypedMath.sol`.

| Helper | Optional member form | Result | Semantics | Bounds |
| --- | --- | --- | --- | --- |
| `TypedMathDelta.add(Wad, WadDelta)` | `wad.addDelta(WadDelta)` | `Wad` | apply signed wad delta | checked unsigned state |
| `TypedMathDelta.sub(Wad, WadDelta)` | `wad.subDelta(WadDelta)` | `Wad` | subtract signed wad delta | checked unsigned state |
| `TypedMathDelta.add(Ray, RayDelta)` | `ray.addDelta(RayDelta)` | `Ray` | apply signed ray delta | checked unsigned state |
| `TypedMathDelta.sub(Ray, RayDelta)` | `ray.subDelta(RayDelta)` | `Ray` | subtract signed ray delta | checked unsigned state |
| `TypedMathDelta.add(Rad, RadDelta)` | `rad.addDelta(RadDelta)` | `Rad` | apply signed rad delta | checked unsigned state |
| `TypedMathDelta.sub(Rad, RadDelta)` | `rad.subDelta(RadDelta)` | `Rad` | subtract signed rad delta | checked unsigned state |
| `TypedMathDelta.mul(Ray, WadDelta)` | `ray.mulDelta(WadDelta)` | `RadDelta` | raw `ray * wadDelta` | `SignedOverflow()` on int256 overflow |
| `TypedMathDelta.mul(Wad, RayDelta)` | `wad.mulDelta(RayDelta)` | `RadDelta` | raw `wad * rayDelta` | `SignedOverflow()` on int256 overflow |

Delta types are signed changes, not signed balances. They are Typed Math
extensions and are not DS-Math-compatible signed arithmetic.

## Excluded Operations

The following operations are intentionally not part of the API:

| Operation | Reason |
| --- | --- |
| `Wad * Wad` | amount-by-amount multiplication has no standard Maker unit result |
| `Wad / Wad` as an operator | ratios must be explicit via `wdiv` |
| `Wad * Ray` or `Ray * Wad` as operators | mixed-unit operator overloads cannot express `Rad` results cleanly |
| `Rad / Ray` or `Rad / Wad` as operators | mixed-unit operator overloads cannot express the desired `Wad` or `Ray` result cleanly |
| `%` overloads | fixed-point remainders are raw `uint256` residues, not normalized fixed-point values |
| `Rad * Rad`, `Rad / Rad`, `Rad.div(Rad)` | rad values are already wad-by-ray products; same-unit fixed-point multiplication would imply a `10**90` unit |
