// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {PrecisionLoss, Rad, Ray, WAD, WAD_TO_RAD, WAD_TO_RAY, Wad, WadFactor} from "./TypedMathTypes.sol";
import {TypedMathCore} from "./TypedMathCore.sol";

/// @notice Internal implementation helpers centered on `Wad` quantities.
library WadMath {
    function add(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) + Wad.unwrap(y));
    }

    function sub(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) - Wad.unwrap(y));
    }

    function wmul(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divRoundHalfUp(Wad.unwrap(x) * WadFactor.unwrap(factor), WAD));
    }

    function wmulDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) * WadFactor.unwrap(factor) / WAD);
    }

    function wdiv(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divRoundHalfUp(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    function wdiv(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divRoundHalfUp(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    function wdivDown(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divDown(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    function wdivDown(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divDown(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    function wdivDownMod(Wad x, Wad y) internal pure returns (uint256) {
        return TypedMathCore.divMod(Wad.unwrap(x) * WAD, Wad.unwrap(y));
    }

    function wdivUp(Wad x, Wad y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divUp(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    function wdivUp(Wad x, WadFactor factor) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divUp(Wad.unwrap(x) * WAD, WadFactor.unwrap(factor)));
    }

    function toWad(uint256 x) internal pure returns (Wad) {
        return Wad.wrap(x * WAD);
    }

    function toWad(Ray x) internal pure returns (Wad) {
        uint256 xRaw = Ray.unwrap(x);
        if (xRaw % WAD_TO_RAY != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAY);
    }

    function toWad(Rad x) internal pure returns (Wad) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % WAD_TO_RAD != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAD);
    }

    function asWad(WadFactor x) internal pure returns (Wad) {
        return Wad.wrap(WadFactor.unwrap(x));
    }

    function truncWad(Ray x) internal pure returns (Wad) {
        return Wad.wrap(Ray.unwrap(x) / WAD_TO_RAY);
    }

    function truncWad(Rad x) internal pure returns (Wad) {
        return Wad.wrap(Rad.unwrap(x) / WAD_TO_RAD);
    }

    function min(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) <= Wad.unwrap(y) ? x : y;
    }

    function max(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) >= Wad.unwrap(y) ? x : y;
    }

    function eq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) == Wad.unwrap(y);
    }

    function neq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) != Wad.unwrap(y);
    }

    function lt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) < Wad.unwrap(y);
    }

    function lte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) <= Wad.unwrap(y);
    }

    function gt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) > Wad.unwrap(y);
    }

    function gte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) >= Wad.unwrap(y);
    }
}
