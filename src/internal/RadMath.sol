// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {RAD, RAY_TO_RAD, Rad, Ray, WAD_TO_RAD, Wad} from "./TypedMathTypes.sol";
import {TypedMathCore} from "./TypedMathCore.sol";

/// @notice Internal implementation helpers centered on `Rad` values and rad-producing cross-unit operations.
library RadMath {
    function add(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) + Rad.unwrap(y));
    }

    function sub(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) - Rad.unwrap(y));
    }

    function mul(Wad x, Ray y) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * Ray.unwrap(y));
    }

    function mul(Ray x, Wad y) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * Wad.unwrap(y));
    }

    function div(Rad x, Ray y) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divDown(Rad.unwrap(x), Ray.unwrap(y)));
    }

    function div(Rad x, Wad y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divDown(Rad.unwrap(x), Wad.unwrap(y)));
    }

    function divUp(Rad x, Ray y) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divUp(Rad.unwrap(x), Ray.unwrap(y)));
    }

    function divUp(Rad x, Wad y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divUp(Rad.unwrap(x), Wad.unwrap(y)));
    }

    function toRad(uint256 x) internal pure returns (Rad) {
        return Rad.wrap(x * RAD);
    }

    function toRad(Wad x) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * WAD_TO_RAD);
    }

    function toRad(Ray x) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * RAY_TO_RAD);
    }

    function min(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) <= Rad.unwrap(y) ? x : y;
    }

    function max(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) >= Rad.unwrap(y) ? x : y;
    }

    function eq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) == Rad.unwrap(y);
    }

    function neq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) != Rad.unwrap(y);
    }

    function lt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) < Rad.unwrap(y);
    }

    function lte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) <= Rad.unwrap(y);
    }

    function gt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) > Rad.unwrap(y);
    }

    function gte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) >= Rad.unwrap(y);
    }
}

