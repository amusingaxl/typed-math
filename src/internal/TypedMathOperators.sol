// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Rad, Ray, Wad, WadFactor} from "./TypedMathTypes.sol";
import {RadMath} from "./RadMath.sol";
import {RayMath} from "./RayMath.sol";
import {WadFactorMath} from "./WadFactorMath.sol";
import {WadMath} from "./WadMath.sol";

/// @notice Adds two wad values.
/// @dev Solidity operator-overload shim for `Wad + Wad`; implementation lives in the type-specific math library.
function addWad(Wad x, Wad y) pure returns (Wad) {
    return WadMath.add(x, y);
}

/// @notice Subtracts one wad value from another.
/// @dev Solidity operator-overload shim for `Wad - Wad`; implementation lives in the type-specific math library.
function subWad(Wad x, Wad y) pure returns (Wad) {
    return WadMath.sub(x, y);
}

/// @notice Returns true when two wad values have the same raw value.
/// @dev Solidity operator-overload shim for `Wad == Wad`; implementation lives in the type-specific math library.
function eqWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.eq(x, y);
}

/// @notice Returns true when two wad values have different raw values.
/// @dev Solidity operator-overload shim for `Wad != Wad`; implementation lives in the type-specific math library.
function neqWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Wad < Wad`; implementation lives in the type-specific math library.
function ltWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad <= Wad`; implementation lives in the type-specific math library.
function lteWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Wad > Wad`; implementation lives in the type-specific math library.
function gtWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad >= Wad`; implementation lives in the type-specific math library.
function gteWad(Wad x, Wad y) pure returns (bool) {
    return WadMath.gte(x, y);
}

/// @notice Adds two wad factors.
/// @dev Solidity operator-overload shim for `WadFactor + WadFactor`; implementation lives in the type-specific math library.
function addWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return WadFactorMath.add(x, y);
}

/// @notice Subtracts one wad factor from another.
/// @dev Solidity operator-overload shim for `WadFactor - WadFactor`; implementation lives in the type-specific math library.
function subWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return WadFactorMath.sub(x, y);
}

/// @notice Multiplies two wad factors and truncates toward zero.
/// @dev Solidity operator-overload shim for `WadFactor * WadFactor`; implementation lives in the type-specific math library.
function wmulDownWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return WadFactorMath.wmulDown(x, y);
}

/// @notice Divides one wad factor by another and truncates toward zero.
/// @dev Solidity operator-overload shim for `WadFactor / WadFactor`; implementation lives in the type-specific math library.
function wdivDownWadFactor(WadFactor x, WadFactor y) pure returns (WadFactor) {
    return WadFactorMath.wdivDown(x, y);
}

/// @notice Returns true when two wad factors have the same raw value.
/// @dev Solidity operator-overload shim for `WadFactor == WadFactor`; implementation lives in the type-specific math library.
function eqWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.eq(x, y);
}

/// @notice Returns true when two wad factors have different raw values.
/// @dev Solidity operator-overload shim for `WadFactor != WadFactor`; implementation lives in the type-specific math library.
function neqWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `WadFactor < WadFactor`; implementation lives in the type-specific math library.
function ltWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `WadFactor <= WadFactor`; implementation lives in the type-specific math library.
function lteWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `WadFactor > WadFactor`; implementation lives in the type-specific math library.
function gtWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `WadFactor >= WadFactor`; implementation lives in the type-specific math library.
function gteWadFactor(WadFactor x, WadFactor y) pure returns (bool) {
    return WadFactorMath.gte(x, y);
}

/// @notice Adds two ray values.
/// @dev Solidity operator-overload shim for `Ray + Ray`; implementation lives in the type-specific math library.
function addRay(Ray x, Ray y) pure returns (Ray) {
    return RayMath.add(x, y);
}

/// @notice Subtracts one ray value from another.
/// @dev Solidity operator-overload shim for `Ray - Ray`; implementation lives in the type-specific math library.
function subRay(Ray x, Ray y) pure returns (Ray) {
    return RayMath.sub(x, y);
}

/// @notice Multiplies two ray values and truncates toward zero.
/// @dev Solidity operator-overload shim for `Ray * Ray`; implementation lives in the type-specific math library.
function rmulDownRay(Ray x, Ray y) pure returns (Ray) {
    return RayMath.rmulDown(x, y);
}

/// @notice Divides one ray value by another and truncates toward zero.
/// @dev Solidity operator-overload shim for `Ray / Ray`; implementation lives in the type-specific math library.
function rdivDownRay(Ray x, Ray y) pure returns (Ray) {
    return RayMath.rdivDown(x, y);
}

/// @notice Returns true when two ray values have the same raw value.
/// @dev Solidity operator-overload shim for `Ray == Ray`; implementation lives in the type-specific math library.
function eqRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.eq(x, y);
}

/// @notice Returns true when two ray values have different raw values.
/// @dev Solidity operator-overload shim for `Ray != Ray`; implementation lives in the type-specific math library.
function neqRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Ray < Ray`; implementation lives in the type-specific math library.
function ltRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray <= Ray`; implementation lives in the type-specific math library.
function lteRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Ray > Ray`; implementation lives in the type-specific math library.
function gtRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray >= Ray`; implementation lives in the type-specific math library.
function gteRay(Ray x, Ray y) pure returns (bool) {
    return RayMath.gte(x, y);
}

/// @notice Adds two rad values.
/// @dev Solidity operator-overload shim for `Rad + Rad`; implementation lives in the type-specific math library.
function addRad(Rad x, Rad y) pure returns (Rad) {
    return RadMath.add(x, y);
}

/// @notice Subtracts one rad value from another.
/// @dev Solidity operator-overload shim for `Rad - Rad`; implementation lives in the type-specific math library.
function subRad(Rad x, Rad y) pure returns (Rad) {
    return RadMath.sub(x, y);
}

/// @notice Returns true when two rad values have the same raw value.
/// @dev Solidity operator-overload shim for `Rad == Rad`; implementation lives in the type-specific math library.
function eqRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.eq(x, y);
}

/// @notice Returns true when two rad values have different raw values.
/// @dev Solidity operator-overload shim for `Rad != Rad`; implementation lives in the type-specific math library.
function neqRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Rad < Rad`; implementation lives in the type-specific math library.
function ltRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad <= Rad`; implementation lives in the type-specific math library.
function lteRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Rad > Rad`; implementation lives in the type-specific math library.
function gtRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad >= Rad`; implementation lives in the type-specific math library.
function gteRad(Rad x, Rad y) pure returns (bool) {
    return RadMath.gte(x, y);
}

