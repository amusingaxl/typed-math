// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {WAD, Wad, WadFactor} from "./TypedMathTypes.sol";
import {TypedMathCore} from "./TypedMathCore.sol";

/// @notice Internal implementation helpers centered on dimensionless wad-scale factors.
library WadFactorMath {
    function add(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) + WadFactor.unwrap(y));
    }

    function sub(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) - WadFactor.unwrap(y));
    }

    function wmul(WadFactor factor, Wad x) internal pure returns (Wad) {
        return Wad.wrap(TypedMathCore.divRoundHalfUp(WadFactor.unwrap(factor) * Wad.unwrap(x), WAD));
    }

    function wmul(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divRoundHalfUp(WadFactor.unwrap(x) * WadFactor.unwrap(y), WAD));
    }

    function wmulDown(WadFactor factor, Wad x) internal pure returns (Wad) {
        return Wad.wrap(WadFactor.unwrap(factor) * Wad.unwrap(x) / WAD);
    }

    function wmulDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(WadFactor.unwrap(x) * WadFactor.unwrap(y) / WAD);
    }

    function wdiv(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divRoundHalfUp(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    function wdivDown(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divDown(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    function wdivDownMod(WadFactor x, WadFactor y) internal pure returns (uint256) {
        return TypedMathCore.divMod(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y));
    }

    function wdivUp(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divUp(WadFactor.unwrap(x) * WAD, WadFactor.unwrap(y)));
    }

    function toWadFactor(uint256 x) internal pure returns (WadFactor) {
        return WadFactor.wrap(x * WAD);
    }

    function toWadFactor(uint256 numerator, uint256 denominator) internal pure returns (WadFactor) {
        return WadFactor.wrap(TypedMathCore.divRoundHalfUp(numerator * WAD, denominator));
    }

    function asWadFactor(Wad x) internal pure returns (WadFactor) {
        return WadFactor.wrap(Wad.unwrap(x));
    }

    function pctToWadFactor(uint256 pct) internal pure returns (WadFactor) {
        return toWadFactor(pct, 100);
    }

    function bpsToWadFactor(uint256 bps) internal pure returns (WadFactor) {
        return toWadFactor(bps, 100_00);
    }

    function min(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.unwrap(x) <= WadFactor.unwrap(y) ? x : y;
    }

    function max(WadFactor x, WadFactor y) internal pure returns (WadFactor) {
        return WadFactor.unwrap(x) >= WadFactor.unwrap(y) ? x : y;
    }

    function eq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) == WadFactor.unwrap(y);
    }

    function neq(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) != WadFactor.unwrap(y);
    }

    function lt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) < WadFactor.unwrap(y);
    }

    function lte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) <= WadFactor.unwrap(y);
    }

    function gt(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) > WadFactor.unwrap(y);
    }

    function gte(WadFactor x, WadFactor y) internal pure returns (bool) {
        return WadFactor.unwrap(x) >= WadFactor.unwrap(y);
    }
}
