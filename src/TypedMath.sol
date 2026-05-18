// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {
    DivisionByZero,
    PrecisionLoss,
    RAD,
    RAY,
    RAY_TO_RAD,
    Rad,
    Ray,
    WAD,
    WAD_TO_RAD,
    WAD_TO_RAY,
    Wad,
    WadFactor
} from "./internal/TypedMathTypes.sol";
import {RadMath} from "./internal/RadMath.sol";
import {RayMath} from "./internal/RayMath.sol";
import {WadFactorMath} from "./internal/WadFactorMath.sol";
import {WadMath} from "./internal/WadMath.sol";

/// @notice Namespaced arithmetic, comparison, and conversion helpers for typed math.
/// @dev Facade over type-focused internal libraries. Same-scale values can still
/// have different dimensions. Quantity multiplication and division use explicit
/// factor or ratio helpers.
library TypedMath {
    /// @notice Adds two wad values.
    function add(Wad x, Wad y) internal pure returns (Wad) {
        return WadMath.add(x, y);
    }

    /// @notice Adds two wad factors.
    function add(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.add(x, y);
    }

    /// @notice Adds two ray values.
    function add(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.add(x, y);
    }

    /// @notice Adds two rad values.
    function add(Rad x, Rad y) internal pure returns (Rad) {
        return RadMath.add(x, y);
    }

    /// @notice Subtracts one wad value from another.
    function sub(Wad x, Wad y) internal pure returns (Wad) {
        return WadMath.sub(x, y);
    }

    /// @notice Subtracts one wad factor from another.
    function sub(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.sub(x, y);
    }

    /// @notice Subtracts one ray value from another.
    function sub(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.sub(x, y);
    }

    /// @notice Subtracts one rad value from another.
    function sub(Rad x, Rad y) internal pure returns (Rad) {
        return RadMath.sub(x, y);
    }

    /// @notice Multiplies a wad by a ray and returns a rad using raw integer multiplication.
    function mul(Wad x, Ray y) internal pure returns (Rad) {
        return RadMath.mul(x, y);
    }

    /// @notice Multiplies a ray by a wad and returns a rad using raw integer multiplication.
    function mul(Ray x, Wad y) internal pure returns (Rad) {
        return RadMath.mul(x, y);
    }

    /// @notice Multiplies a wad quantity by a wad factor using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(x * factor + WAD / 2) / WAD`.
    function wmul(Wad x, WadFactor factor) internal pure returns (Wad) {
        return WadMath.wmul(x, factor);
    }

    /// @notice Multiplies a wad factor by a wad quantity using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(factor * x + WAD / 2) / WAD`.
    function wmul(WadFactor factor, Wad x) internal pure returns (Wad) {
        return WadFactorMath.wmul(factor, x);
    }

    /// @notice Multiplies two wad factors using MakerDAO wmul half-up rounding.
    /// @dev Equivalent to `(x * y + WAD / 2) / WAD`.
    function wmul(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.wmul(x, y);
    }

    /// @notice Multiplies a wad quantity by a wad factor and truncates toward zero.
    /// @dev Equivalent to `(x * factor) / WAD`.
    function wmulDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return WadMath.wmulDown(x, factor);
    }

    /// @notice Multiplies a wad factor by a wad quantity and truncates toward zero.
    /// @dev Equivalent to `(factor * x) / WAD`.
    function wmulDown(WadFactor factor, Wad x) internal pure returns (Wad) {
        return WadFactorMath.wmulDown(factor, x);
    }

    /// @notice Multiplies two wad factors and truncates toward zero.
    /// @dev Equivalent to `(x * y) / WAD`.
    function wmulDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.wmulDown(x, y);
    }

    /// @notice Multiplies two ray values using MakerDAO rmul half-up rounding.
    /// @dev Equivalent to `(x * y + RAY / 2) / RAY`.
    function rmul(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.rmul(x, y);
    }

    /// @notice Multiplies two ray values and truncates toward zero.
    /// @dev Equivalent to `(x * y) / RAY`.
    function rmulDown(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.rmulDown(x, y);
    }

    /// @notice Divides a rad by a ray and returns a wad using raw integer division.
    function div(Rad x, Ray y) internal pure returns (Wad) {
        return RadMath.div(x, y);
    }

    /// @notice Divides a rad by a wad and returns a ray using raw integer division.
    function div(Rad x, Wad y) internal pure returns (Ray) {
        return RadMath.div(x, y);
    }

    /// @notice Divides one wad quantity by another using MakerDAO wdiv half-up rounding and returns a wad factor.
    /// @dev Equivalent to `(x * WAD + y / 2) / y`.
    function wdiv(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadMath.wdiv(x, y);
    }

    /// @notice Divides a wad quantity by a wad factor using MakerDAO wdiv half-up rounding.
    /// @dev Equivalent to `(x * WAD + factor / 2) / factor`.
    function wdiv(Wad x, WadFactor factor) internal pure returns (Wad) {
        return WadMath.wdiv(x, factor);
    }

    /// @notice Divides one wad factor by another using MakerDAO wdiv half-up rounding.
    /// @dev Equivalent to `(x * WAD + y / 2) / y`.
    function wdiv(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.wdiv(x, y);
    }

    /// @notice Divides one wad quantity by another and truncates toward zero, returning a wad factor.
    /// @dev Equivalent to `(x * WAD) / y`.
    function wdivDown(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadMath.wdivDown(x, y);
    }

    /// @notice Divides a wad quantity by a wad factor and truncates toward zero.
    /// @dev Equivalent to `(x * WAD) / factor`.
    function wdivDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return WadMath.wdivDown(x, factor);
    }

    /// @notice Divides one wad factor by another and truncates toward zero.
    /// @dev Equivalent to `(x * WAD) / y`.
    function wdivDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.wdivDown(x, y);
    }

    /// @notice Returns the raw remainder paired with down-rounding wad quantity division.
    /// @dev Equivalent to `(x * WAD) % y`. Pairs with `wdivDown`, not half-up `wdiv`.
    /// Do not wrap the returned residue as `Wad` or `WadFactor`.
    function wdivDownMod(Wad x, Wad y) internal pure returns (uint256) {
        return WadMath.wdivDownMod(x, y);
    }

    /// @notice Returns the raw remainder paired with down-rounding wad factor division.
    /// @dev Equivalent to `(x * WAD) % y`. Pairs with `wdivDown` or `/`, not half-up `wdiv`.
    /// Do not wrap the returned residue as `Wad` or `WadFactor`.
    function wdivDownMod(WadFactor x, WadFactor y) internal pure returns (uint256) {
        return WadFactorMath.wdivDownMod(x, y);
    }

    /// @notice Divides one ray value by another using MakerDAO rdiv half-up rounding.
    /// @dev Equivalent to `(x * RAY + y / 2) / y`.
    function rdiv(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.rdiv(x, y);
    }

    /// @notice Divides one ray value by another and truncates toward zero.
    /// @dev Equivalent to `(x * RAY) / y`.
    function rdivDown(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.rdivDown(x, y);
    }

    /// @notice Returns the raw remainder paired with down-rounding ray division.
    /// @dev Equivalent to `(x * RAY) % y`. Pairs with `rdivDown` or `/`, not half-up `rdiv`.
    /// Do not wrap the returned residue as `Ray`.
    function rdivDownMod(Ray x, Ray y) internal pure returns (uint256) {
        return RayMath.rdivDownMod(x, y);
    }

    /// @notice Divides a rad by a ray and returns a wad, rounding up toward positive infinity.
    function divUp(Rad x, Ray y) internal pure returns (Wad) {
        return RadMath.divUp(x, y);
    }

    /// @notice Divides a rad by a wad and returns a ray, rounding up toward positive infinity.
    function divUp(Rad x, Wad y) internal pure returns (Ray) {
        return RadMath.divUp(x, y);
    }

    /// @notice Divides one wad quantity by another and returns a wad factor, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / y)`.
    function wdivUp(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadMath.wdivUp(x, y);
    }

    /// @notice Divides a wad quantity by a wad factor, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / factor)`.
    function wdivUp(Wad x, WadFactor factor) internal pure returns (Wad) {
        return WadMath.wdivUp(x, factor);
    }

    /// @notice Divides one wad factor by another, rounding up.
    /// @dev Equivalent to `ceil((x * WAD) / y)`.
    function wdivUp(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.wdivUp(x, y);
    }

    /// @notice Divides one ray value by another, rounding up toward positive infinity.
    /// @dev Equivalent to `ceil((x * RAY) / y)`.
    function rdivUp(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.rdivUp(x, y);
    }

    /// @notice Converts an unscaled unsigned integer to wad by multiplying by 10**18.
    function toWad(uint256 x) internal pure returns (Wad) {
        return WadMath.toWad(x);
    }

    /// @notice Converts ray to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw ray value is divisible by 10**9.
    function toWad(Ray x) internal pure returns (Wad) {
        return WadMath.toWad(x);
    }

    /// @notice Converts rad to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**27.
    function toWad(Rad x) internal pure returns (Wad) {
        return WadMath.toWad(x);
    }

    /// @notice Explicitly reinterprets a wad factor as a wad quantity without rescaling.
    /// @dev Raw-preserving semantic cast, not a unit conversion.
    function asWad(WadFactor x) internal pure returns (Wad) {
        return WadMath.asWad(x);
    }

    /// @notice Converts an unscaled unsigned integer to ray by multiplying by 10**27.
    function toRay(uint256 x) internal pure returns (Ray) {
        return RayMath.toRay(x);
    }

    /// @notice Converts wad to ray exactly by multiplying by 10**9.
    function toRay(Wad x) internal pure returns (Ray) {
        return RayMath.toRay(x);
    }

    /// @notice Converts rad to ray exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**18.
    function toRay(Rad x) internal pure returns (Ray) {
        return RayMath.toRay(x);
    }

    /// @notice Converts an unscaled unsigned integer to rad by multiplying by 10**45.
    function toRad(uint256 x) internal pure returns (Rad) {
        return RadMath.toRad(x);
    }

    /// @notice Converts wad to rad exactly by multiplying by 10**27.
    function toRad(Wad x) internal pure returns (Rad) {
        return RadMath.toRad(x);
    }

    /// @notice Converts ray to rad exactly by multiplying by 10**18.
    function toRad(Ray x) internal pure returns (Rad) {
        return RadMath.toRad(x);
    }

    /// @notice Converts ray to wad by truncating toward zero.
    function truncWad(Ray x) internal pure returns (Wad) {
        return WadMath.truncWad(x);
    }

    /// @notice Converts rad to wad by truncating toward zero.
    function truncWad(Rad x) internal pure returns (Wad) {
        return WadMath.truncWad(x);
    }

    /// @notice Converts rad to ray by truncating toward zero.
    function truncRay(Rad x) internal pure returns (Ray) {
        return RayMath.truncRay(x);
    }

    /// @notice Converts an unscaled unsigned integer to a wad factor.
    /// @dev `toWadFactor(1)` represents 100%.
    function toWadFactor(uint256 x) internal pure returns (WadFactor) {
        return WadFactorMath.toWadFactor(x);
    }

    /// @notice Converts a fraction to a wad factor using half-up rounding.
    /// @dev `toWadFactor(1, 100)` represents 1%.
    function toWadFactor(uint256 numerator, uint256 denominator) internal pure returns (WadFactor) {
        return WadFactorMath.toWadFactor(numerator, denominator);
    }

    /// @notice Explicitly reinterprets a wad quantity as a wad factor without rescaling.
    /// @dev Raw-preserving semantic cast, not a unit conversion.
    function asWadFactor(Wad x) internal pure returns (WadFactor) {
        return WadFactorMath.asWadFactor(x);
    }

    /// @notice Converts a whole percentage to a wad factor.
    /// @dev `pctToWadFactor(5)` represents 5%.
    function pctToWadFactor(uint256 pct) internal pure returns (WadFactor) {
        return WadFactorMath.pctToWadFactor(pct);
    }

    /// @notice Converts basis points to a wad factor.
    /// @dev Write raw bps with two-decimal notation; `bpsToWadFactor(1_00)` represents 1%.
    function bpsToWadFactor(uint256 bps) internal pure returns (WadFactor) {
        return WadFactorMath.bpsToWadFactor(bps);
    }

    /// @notice Returns the smaller of two wad values.
    function min(Wad x, Wad y) internal pure returns (Wad) {
        return WadMath.min(x, y);
    }

    /// @notice Returns the smaller of two wad factors.
    function min(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.min(x, y);
    }

    /// @notice Returns the smaller of two ray values.
    function min(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.min(x, y);
    }

    /// @notice Returns the smaller of two rad values.
    function min(Rad x, Rad y) internal pure returns (Rad) {
        return RadMath.min(x, y);
    }

    /// @notice Returns the larger of two wad values.
    function max(Wad x, Wad y) internal pure returns (Wad) {
        return WadMath.max(x, y);
    }

    /// @notice Returns the larger of two wad factors.
    function max(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactorMath.max(x, y);
    }

    /// @notice Returns the larger of two ray values.
    function max(Ray x, Ray y) internal pure returns (Ray) {
        return RayMath.max(x, y);
    }

    /// @notice Returns the larger of two rad values.
    function max(Rad x, Rad y) internal pure returns (Rad) {
        return RadMath.max(x, y);
    }

    /// @notice Returns true when two wad values have the same raw value.
    function eq(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.eq(x, y);
    }

    /// @notice Returns true when two wad factors have the same raw value.
    function eq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.eq(x, y);
    }

    /// @notice Returns true when two ray values have the same raw value.
    function eq(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.eq(x, y);
    }

    /// @notice Returns true when two rad values have the same raw value.
    function eq(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.eq(x, y);
    }

    /// @notice Returns true when two wad values have different raw values.
    function neq(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.neq(x, y);
    }

    /// @notice Returns true when two wad factors have different raw values.
    function neq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.neq(x, y);
    }

    /// @notice Returns true when two ray values have different raw values.
    function neq(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.neq(x, y);
    }

    /// @notice Returns true when two rad values have different raw values.
    function neq(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.neq(x, y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.lt(x, y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.lt(x, y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.lt(x, y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.lt(x, y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.lte(x, y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.lte(x, y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.lte(x, y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.lte(x, y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.gt(x, y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.gt(x, y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.gt(x, y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.gt(x, y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Wad x, Wad y) internal pure returns (bool) {
        return WadMath.gte(x, y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactorMath.gte(x, y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Ray x, Ray y) internal pure returns (bool) {
        return RayMath.gte(x, y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Rad x, Rad y) internal pure returns (bool) {
        return RadMath.gte(x, y);
    }
}
