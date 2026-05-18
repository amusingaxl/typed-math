// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {PrecisionLoss, RAY, RAY_TO_RAD, Rad, Ray, WAD_TO_RAY, Wad} from "./TypedMathTypes.sol";
import {TypedMathCore} from "./TypedMathCore.sol";

/// @notice Internal implementation helpers centered on `Ray` values.
library RayMath {
    function add(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) + Ray.unwrap(y));
    }

    function sub(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) - Ray.unwrap(y));
    }

    function rmul(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divRoundHalfUp(Ray.unwrap(x) * Ray.unwrap(y), RAY));
    }

    function rmulDown(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) * Ray.unwrap(y) / RAY);
    }

    function rdiv(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divRoundHalfUp(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    function rdivDown(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divDown(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    function rdivDownMod(Ray x, Ray y) internal pure returns (uint256) {
        return TypedMathCore.divMod(Ray.unwrap(x) * RAY, Ray.unwrap(y));
    }

    function rdivUp(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(TypedMathCore.divUp(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    function toRay(uint256 x) internal pure returns (Ray) {
        return Ray.wrap(x * RAY);
    }

    function toRay(Wad x) internal pure returns (Ray) {
        return Ray.wrap(Wad.unwrap(x) * WAD_TO_RAY);
    }

    function toRay(Rad x) internal pure returns (Ray) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % RAY_TO_RAD != 0) revert PrecisionLoss();
        return Ray.wrap(xRaw / RAY_TO_RAD);
    }

    function truncRay(Rad x) internal pure returns (Ray) {
        return Ray.wrap(Rad.unwrap(x) / RAY_TO_RAD);
    }

    function min(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) <= Ray.unwrap(y) ? x : y;
    }

    function max(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) >= Ray.unwrap(y) ? x : y;
    }

    function eq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) == Ray.unwrap(y);
    }

    function neq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) != Ray.unwrap(y);
    }

    function lt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) < Ray.unwrap(y);
    }

    function lte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) <= Ray.unwrap(y);
    }

    function gt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) > Ray.unwrap(y);
    }

    function gte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) >= Ray.unwrap(y);
    }
}
