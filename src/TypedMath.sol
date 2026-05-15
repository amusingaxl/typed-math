// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

/// @title TypedMath
/// @notice Dimension-aware, strongly typed DS-Math-successor fixed-point math.
/// @dev Same-unit addition, subtraction, and comparisons are exposed through
/// global operators. Mixed-dimension arithmetic uses `TypedMath` functions or
/// member-style helpers because Solidity operator overloads cannot bind mixed
/// user-defined value types.
/// @custom:ds-math-compatible Unsigned named helpers `wmul`, `wdiv`, `rmul`,
/// and `rdiv` use the same half-up formulas as DS-Math.
/// @custom:typed-math-extension `Rad`, cross-unit helpers, down-rounding
/// operators and `*Down` helpers, unsigned `wdivUp`, `rdivUp`, and cross-unit
/// `divUp` helpers, `*Mod` helpers, same-unit `min`/`max`, `WadFactor`,
/// member-style helpers, and conversion helpers are Typed Math extensions and
/// should not be treated as DS-Math behavior by implication.
/// @custom:overflow Solidity checked arithmetic is used throughout. Overflow and
/// underflow revert with Solidity panic errors unless a function documents a custom
/// error.
/// @custom:rounding Fixed-point factor/ray operators and `*Down` helpers
/// truncate toward zero. Named `wmul`, `wdiv`, `rmul`, and `rdiv` helpers round
/// half up. Cross-unit `rad / wad|ray` divisions truncate toward zero. `wdivUp`,
/// `rdivUp`, and cross-unit `divUp` helpers round up toward positive infinity.
/// @custom:conversions Exact narrowing conversions revert with `PrecisionLoss`.
/// Intentional lossy narrowing conversions use `truncWad` or `truncRay`.

/// @notice Unsigned wad quantity scaled by 10**18.
type Wad is uint256;
/// @notice Unsigned dimensionless wad-scale factor, scaled by 10**18.
type WadFactor is uint256;
/// @notice Unsigned ray rate, index, or price factor scaled by 10**27.
type Ray is uint256;
/// @notice Unsigned rad internal accounting quantity scaled by 10**45.
type Rad is uint256;

uint256 constant WAD = 10 ** 18;
uint256 constant RAY = 10 ** 27;
uint256 constant RAD = 10 ** 45;

uint256 constant WAD_TO_RAY = 10 ** 9;
uint256 constant RAY_TO_RAD = 10 ** 18;
uint256 constant WAD_TO_RAD = 10 ** 27;

/// @notice Raised when a division denominator is zero.
error DivisionByZero();
/// @notice Raised when an exact conversion would lose fractional precision.
error PrecisionLoss();

/// @notice Namespaced arithmetic, comparison, and conversion helpers for typed math.
/// @dev Same-scale values can still have different dimensions. Quantity
/// multiplication and division use explicit factor or ratio helpers.
library TypedMath {
    /// @notice Adds two wad values.
    function add(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) + Wad.unwrap(y));
    }

    /// @notice Adds two wad factors.
    function add(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) + WadFactor.unwrap(y));
    }

    /// @notice Adds two ray values.
    function add(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) + Ray.unwrap(y));
    }

    /// @notice Adds two rad values.
    function add(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) + Rad.unwrap(y));
    }

    /// @notice Subtracts one wad value from another.
    function sub(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) - Wad.unwrap(y));
    }

    /// @notice Subtracts one wad factor from another.
    function sub(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) - WadFactor.unwrap(y));
    }

    /// @notice Subtracts one ray value from another.
    function sub(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) - Ray.unwrap(y));
    }

    /// @notice Subtracts one rad value from another.
    function sub(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) - Rad.unwrap(y));
    }

    /// @notice Multiplies a wad by a ray and returns a rad using raw integer multiplication.
    function mul(Wad x, Ray y) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * Ray.unwrap(y));
    }

    /// @notice Multiplies a ray by a wad and returns a rad using raw integer multiplication.
    function mul(Ray x, Wad y) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * Wad.unwrap(y));
    }

    /// @notice Multiplies a wad quantity by a wad factor using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(x * factor + WAD / 2) / WAD`.
    function wmul(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(_divRoundHalfUp(Wad.unwrap(x) * WadFactor.unwrap(factor), WAD));
    }

    /// @notice Multiplies a wad factor by a wad quantity using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(factor * x + WAD / 2) / WAD`.
    function wmul(WadFactor factor, Wad x) internal pure returns (Wad) {
        return Wad.wrap(_divRoundHalfUp(WadFactor.unwrap(factor) * Wad.unwrap(x), WAD));
    }

    /// @notice Multiplies two wad factors using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(x * y + WAD / 2) / WAD`.
    function wmul(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divRoundHalfUp(WadFactor.unwrap(x) * WadFactor.unwrap(y), WAD));
    }

    /// @notice Multiplies a wad quantity by a wad factor and truncates toward zero.
    /// @dev Equivalent to `(x * factor) / WAD`.
    function wmulDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) * WadFactor.unwrap(factor) / WAD);
    }

    /// @notice Multiplies a wad factor by a wad quantity and truncates toward zero.
    /// @dev Equivalent to `(factor * x) / WAD`.
    function wmulDown(WadFactor factor, Wad x) internal pure returns (Wad) {
        return Wad.wrap(WadFactor.unwrap(factor) * Wad.unwrap(x) / WAD);
    }

    /// @notice Multiplies two wad factors and truncates toward zero.
    /// @dev Equivalent to `(x * y) / WAD`.
    function wmulDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) * WadFactor.unwrap(y) / WAD);
    }

    /// @notice Multiplies two ray values using MakerDAO rmul half-up rounding.
    /// @dev Equivalent to `(x * y + RAY / 2) / RAY`.
    function rmul(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(_divRoundHalfUp(Ray.unwrap(x) * Ray.unwrap(y), RAY));
    }

    /// @notice Multiplies two ray values and truncates toward zero.
    /// @dev Equivalent to `(x * y) / RAY`.
    function rmulDown(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) * Ray.unwrap(y) / RAY);
    }

    /// @notice Divides a rad by a ray and returns a wad using raw integer division.
    function div(Rad x, Ray y) internal pure returns (Wad) {
        uint256 yRaw = Ray.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Wad.wrap(Rad.unwrap(x) / yRaw);
    }

    /// @notice Divides a rad by a wad and returns a ray using raw integer division.
    function div(Rad x, Wad y) internal pure returns (Ray) {
        uint256 yRaw = Wad.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Ray.wrap(Rad.unwrap(x) / yRaw);
    }

    /// @notice Divides one wad quantity by another using MakerDAO wdiv half-up rounding and returns a wad factor.
    /// @dev Equivalent to `(x * WAD + y / 2) / y`.
    function wdiv(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divRoundHalfUp(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    /// @notice Divides a wad quantity by a wad factor using MakerDAO wdiv half-up rounding.
    /// @dev Equivalent to `(x * WAD + factor / 2) / factor`.
    function wdiv(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(_divRoundHalfUp(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    /// @notice Divides one wad factor by another using MakerDAO wdiv half-up rounding.
    /// @dev Equivalent to `(x * WAD + y / 2) / y`.
    function wdiv(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divRoundHalfUp(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    /// @notice Divides one wad quantity by another and truncates toward zero, returning a wad factor.
    /// @dev Equivalent to `(x * WAD) / y`.
    function wdivDown(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divDown(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    /// @notice Divides a wad quantity by a wad factor and truncates toward zero.
    /// @dev Equivalent to `(x * WAD) / factor`.
    function wdivDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(_divDown(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    /// @notice Divides one wad factor by another and truncates toward zero.
    /// @dev Equivalent to `(x * WAD) / y`.
    function wdivDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divDown(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    /// @notice Returns the raw remainder of down-rounding wad quantity division.
    /// @dev Equivalent to `(x * WAD) % y`.
    function wdivMod(Wad x, Wad y) internal pure returns (uint256) {
        return _divMod(Wad.unwrap(x) * WAD, Wad.unwrap(y));
    }

    /// @notice Returns the raw remainder of down-rounding wad factor division.
    /// @dev Equivalent to `(x * WAD) % y`.
    function wdivMod(WadFactor x, WadFactor y) internal pure returns (uint256) {
        return _divMod(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y));
    }

    /// @notice Divides one ray value by another using MakerDAO rdiv half-up rounding.
    /// @dev Equivalent to `(x * RAY + y / 2) / y`.
    function rdiv(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(_divRoundHalfUp(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    /// @notice Divides one ray value by another and truncates toward zero.
    /// @dev Equivalent to `(x * RAY) / y`.
    function rdivDown(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(_divDown(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    /// @notice Returns the raw remainder of down-rounding ray division.
    /// @dev Equivalent to `(x * RAY) % y`.
    function rdivMod(Ray x, Ray y) internal pure returns (uint256) {
        return _divMod(Ray.unwrap(x) * RAY, Ray.unwrap(y));
    }

    /// @notice Divides a rad by a ray and returns a wad, rounding up toward positive infinity.
    function divUp(Rad x, Ray y) internal pure returns (Wad) {
        return Wad.wrap(_divUp(Rad.unwrap(x), Ray.unwrap(y)));
    }

    /// @notice Divides a rad by a wad and returns a ray, rounding up toward positive infinity.
    function divUp(Rad x, Wad y) internal pure returns (Ray) {
        return Ray.wrap(_divUp(Rad.unwrap(x), Wad.unwrap(y)));
    }

    /// @notice Divides one wad quantity by another and returns a wad factor, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / y)`.
    function wdivUp(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divUp(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    /// @notice Divides a wad quantity by a wad factor, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / factor)`.
    function wdivUp(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(_divUp(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    /// @notice Divides one wad factor by another, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / y)`.
    function wdivUp(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divUp(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    /// @notice Divides one ray value by another, rounding up toward positive infinity.
    /// @dev Equivalent to `ceil((x * RAY) / y)`.
    function rdivUp(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(_divUp(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    /// @notice Converts an unscaled unsigned integer to wad by multiplying by 10**18.
    function toWad(uint256 x) internal pure returns (Wad) {
        return Wad.wrap(x * WAD);
    }

    /// @notice Converts ray to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw ray value is divisible by 10**9.
    function toWad(Ray x) internal pure returns (Wad) {
        uint256 xRaw = Ray.unwrap(x);
        if (xRaw % WAD_TO_RAY != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAY);
    }

    /// @notice Converts rad to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**27.
    function toWad(Rad x) internal pure returns (Wad) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % WAD_TO_RAD != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAD);
    }

    /// @notice Explicitly treats a wad factor as a wad quantity without rescaling.
    function toWad(WadFactor x) internal pure returns (Wad) {
        return Wad.wrap(WadFactor.unwrap(x));
    }

    /// @notice Converts an unscaled unsigned integer to ray by multiplying by 10**27.
    function toRay(uint256 x) internal pure returns (Ray) {
        return Ray.wrap(x * RAY);
    }

    /// @notice Converts wad to ray exactly by multiplying by 10**9.
    function toRay(Wad x) internal pure returns (Ray) {
        return Ray.wrap(Wad.unwrap(x) * WAD_TO_RAY);
    }

    /// @notice Converts rad to ray exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**18.
    function toRay(Rad x) internal pure returns (Ray) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % RAY_TO_RAD != 0) revert PrecisionLoss();
        return Ray.wrap(xRaw / RAY_TO_RAD);
    }

    /// @notice Converts an unscaled unsigned integer to rad by multiplying by 10**45.
    function toRad(uint256 x) internal pure returns (Rad) {
        return Rad.wrap(x * RAD);
    }

    /// @notice Converts wad to rad exactly by multiplying by 10**27.
    function toRad(Wad x) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * WAD_TO_RAD);
    }

    /// @notice Converts ray to rad exactly by multiplying by 10**18.
    function toRad(Ray x) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * RAY_TO_RAD);
    }

    /// @notice Converts ray to wad by truncating toward zero.
    function truncWad(Ray x) internal pure returns (Wad) {
        return Wad.wrap(Ray.unwrap(x) / WAD_TO_RAY);
    }

    /// @notice Converts rad to wad by truncating toward zero.
    function truncWad(Rad x) internal pure returns (Wad) {
        return Wad.wrap(Rad.unwrap(x) / WAD_TO_RAD);
    }

    /// @notice Converts rad to ray by truncating toward zero.
    function truncRay(Rad x) internal pure returns (Ray) {
        return Ray.wrap(Rad.unwrap(x) / RAY_TO_RAD);
    }

    /// @notice Converts an unscaled unsigned integer to a wad factor.
    /// @dev `toWadFactor(1)` represents 100%.
    function toWadFactor(uint256 x) internal pure returns (WadFactor) {
        return WadFactor.wrap(x * WAD);
    }

    /// @notice Converts a fraction to a wad factor using half-up rounding.
    /// @dev `toWadFactor(1, 100)` represents 1%.
    function toWadFactor(uint256 numerator, uint256 denominator) internal pure returns (WadFactor) {
        return WadFactor.wrap(_divRoundHalfUp(numerator * WAD, denominator));
    }

    /// @notice Explicitly treats a wad quantity as a wad factor without rescaling.
    function toWadFactor(Wad x) internal pure returns (WadFactor) {
        return WadFactor.wrap(Wad.unwrap(x));
    }

    /// @notice Converts a whole percentage to a wad factor.
    /// @dev `pctToWadFactor(5)` represents 5%.
    function pctToWadFactor(uint256 pct) internal pure returns (WadFactor) {
        return toWadFactor(pct, 100);
    }

    /// @notice Converts basis points to a wad factor.
    /// @dev Write raw bps with two-decimal notation; `bpsToWadFactor(1_00)` represents 1%.
    function bpsToWadFactor(uint256 bps) internal pure returns (WadFactor) {
        return toWadFactor(bps, 100_00);
    }

    /// @notice Returns the smaller of two wad values.
    function min(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) <= Wad.unwrap(y) ? x : y;
    }

    /// @notice Returns the smaller of two wad factors.
    function min(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.unwrap(x) <= WadFactor.unwrap(y) ? x : y;
    }

    /// @notice Returns the smaller of two ray values.
    function min(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) <= Ray.unwrap(y) ? x : y;
    }

    /// @notice Returns the smaller of two rad values.
    function min(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) <= Rad.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two wad values.
    function max(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) >= Wad.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two wad factors.
    function max(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.unwrap(x) >= WadFactor.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two ray values.
    function max(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) >= Ray.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two rad values.
    function max(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) >= Rad.unwrap(y) ? x : y;
    }

    /// @notice Returns true when two wad values have the same raw value.
    function eq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) == Wad.unwrap(y);
    }

    /// @notice Returns true when two wad factors have the same raw value.
    function eq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) == WadFactor.unwrap(y);
    }

    /// @notice Returns true when two ray values have the same raw value.
    function eq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) == Ray.unwrap(y);
    }

    /// @notice Returns true when two rad values have the same raw value.
    function eq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) == Rad.unwrap(y);
    }

    /// @notice Returns true when two wad values have different raw values.
    function neq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) != Wad.unwrap(y);
    }

    /// @notice Returns true when two wad factors have different raw values.
    function neq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) != WadFactor.unwrap(y);
    }

    /// @notice Returns true when two ray values have different raw values.
    function neq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) != Ray.unwrap(y);
    }

    /// @notice Returns true when two rad values have different raw values.
    function neq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) != Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) < Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) < WadFactor.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) < Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) < Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) <= Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) <= WadFactor.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) <= Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) <= Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) > Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) > WadFactor.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) > Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) > Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) >= Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) >= WadFactor.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) >= Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) >= Rad.unwrap(y);
    }

    /// @dev Divides unsigned integers, truncating toward zero.
    function _divDown(uint256 numerator, uint256 denominator) private pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return numerator / denominator;
    }

    /// @dev Divides unsigned integers, rounding half up.
    function _divRoundHalfUp(uint256 numerator, uint256 denominator) private pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return (numerator + denominator / 2) / denominator;
    }

    /// @dev Divides unsigned integers, rounding up.
    function _divUp(uint256 numerator, uint256 denominator) private pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }

    /// @dev Returns the unsigned integer division remainder.
    function _divMod(uint256 numerator, uint256 denominator) private pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return numerator % denominator;
    }
}

/// @notice Adds two wad values.
/// @dev Solidity operator-overload shim for `Wad + Wad`; implementation lives in `TypedMath`.
function addWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one wad value from another.
/// @dev Solidity operator-overload shim for `Wad - Wad`; implementation lives in `TypedMath`.
function subWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.sub(x, y);
}

/// @notice Returns true when two wad values have the same raw value.
/// @dev Solidity operator-overload shim for `Wad == Wad`; implementation lives in `TypedMath`.
function eqWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two wad values have different raw values.
/// @dev Solidity operator-overload shim for `Wad != Wad`; implementation lives in `TypedMath`.
function neqWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Wad < Wad`; implementation lives in `TypedMath`.
function ltWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad <= Wad`; implementation lives in `TypedMath`.
function lteWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Wad > Wad`; implementation lives in `TypedMath`.
function gtWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad >= Wad`; implementation lives in `TypedMath`.
function gteWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two wad factors.
/// @dev Solidity operator-overload shim for `WadFactor + WadFactor`; implementation lives in `TypedMath`.
function addWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one wad factor from another.
/// @dev Solidity operator-overload shim for `WadFactor - WadFactor`; implementation lives in `TypedMath`.
function subWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two wad factors and truncates toward zero.
/// @dev Solidity operator-overload shim for `WadFactor * WadFactor`; implementation lives in `TypedMath`.
function wmulDownWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return TypedMath.wmulDown(x, y);
}

/// @notice Divides one wad factor by another and truncates toward zero.
/// @dev Solidity operator-overload shim for `WadFactor / WadFactor`; implementation lives in `TypedMath`.
function wdivDownWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return TypedMath.wdivDown(x, y);
}

/// @notice Returns true when two wad factors have the same raw value.
/// @dev Solidity operator-overload shim for `WadFactor == WadFactor`; implementation lives in `TypedMath`.
function eqWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two wad factors have different raw values.
/// @dev Solidity operator-overload shim for `WadFactor != WadFactor`; implementation lives in `TypedMath`.
function neqWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `WadFactor < WadFactor`; implementation lives in `TypedMath`.
function ltWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `WadFactor <= WadFactor`; implementation lives in `TypedMath`.
function lteWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `WadFactor > WadFactor`; implementation lives in `TypedMath`.
function gtWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `WadFactor >= WadFactor`; implementation lives in `TypedMath`.
function gteWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two ray values.
/// @dev Solidity operator-overload shim for `Ray + Ray`; implementation lives in `TypedMath`.
function addRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one ray value from another.
/// @dev Solidity operator-overload shim for `Ray - Ray`; implementation lives in `TypedMath`.
function subRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two ray values and truncates toward zero.
/// @dev Solidity operator-overload shim for `Ray * Ray`; implementation lives in `TypedMath`.
function rmulDownRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.rmulDown(x, y);
}

/// @notice Divides one ray value by another and truncates toward zero.
/// @dev Solidity operator-overload shim for `Ray / Ray`; implementation lives in `TypedMath`.
function rdivDownRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.rdivDown(x, y);
}

/// @notice Returns true when two ray values have the same raw value.
/// @dev Solidity operator-overload shim for `Ray == Ray`; implementation lives in `TypedMath`.
function eqRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two ray values have different raw values.
/// @dev Solidity operator-overload shim for `Ray != Ray`; implementation lives in `TypedMath`.
function neqRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Ray < Ray`; implementation lives in `TypedMath`.
function ltRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray <= Ray`; implementation lives in `TypedMath`.
function lteRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Ray > Ray`; implementation lives in `TypedMath`.
function gtRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray >= Ray`; implementation lives in `TypedMath`.
function gteRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two rad values.
/// @dev Solidity operator-overload shim for `Rad + Rad`; implementation lives in `TypedMath`.
function addRad(Rad x, Rad y) pure returns (Rad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one rad value from another.
/// @dev Solidity operator-overload shim for `Rad - Rad`; implementation lives in `TypedMath`.
function subRad(Rad x, Rad y) pure returns (Rad) {
    return TypedMath.sub(x, y);
}

/// @notice Returns true when two rad values have the same raw value.
/// @dev Solidity operator-overload shim for `Rad == Rad`; implementation lives in `TypedMath`.
function eqRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two rad values have different raw values.
/// @dev Solidity operator-overload shim for `Rad != Rad`; implementation lives in `TypedMath`.
function neqRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Rad < Rad`; implementation lives in `TypedMath`.
function ltRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad <= Rad`; implementation lives in `TypedMath`.
function lteRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Rad > Rad`; implementation lives in `TypedMath`.
function gtRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad >= Rad`; implementation lives in `TypedMath`.
function gteRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Enables arithmetic and comparison operators for `Wad` globally.
using {
    addWad as +,
    subWad as -,
    eqWad as ==,
    neqWad as !=,
    ltWad as <,
    lteWad as <=,
    gtWad as >,
    gteWad as >=
} for Wad global;

/// @notice Enables member-style helpers for `Wad`.
using TypedMath for Wad global;

/// @notice Enables arithmetic and comparison operators for `WadFactor` globally.
using {
    addWadFactor as +,
    subWadFactor as -,
    wmulDownWadFactor as *,
    wdivDownWadFactor as /,
    eqWadFactor as ==,
    neqWadFactor as !=,
    ltWadFactor as <,
    lteWadFactor as <=,
    gtWadFactor as >,
    gteWadFactor as >=
} for WadFactor global;

/// @notice Enables member-style helpers for `WadFactor`.
using TypedMath for WadFactor global;

/// @notice Enables arithmetic and comparison operators for `Ray` globally.
using {
    addRay as +,
    subRay as -,
    rmulDownRay as *,
    rdivDownRay as /,
    eqRay as ==,
    neqRay as !=,
    ltRay as <,
    lteRay as <=,
    gtRay as >,
    gteRay as >=
} for Ray global;

/// @notice Enables member-style helpers for `Ray`.
using TypedMath for Ray global;

/// @notice Enables arithmetic and comparison operators for `Rad` globally.
using {
    addRad as +,
    subRad as -,
    eqRad as ==,
    neqRad as !=,
    ltRad as <,
    lteRad as <=,
    gtRad as >,
    gteRad as >=
} for Rad global;

/// @notice Enables `rad.add(rad)`, `rad.sub(rad)`, `rad.min(rad)`, `rad.max(rad)`, `rad.div(ray)`, `rad.divUp(ray)`, `rad.div(wad)`, and `rad.divUp(wad)`.
using TypedMath for Rad global;
