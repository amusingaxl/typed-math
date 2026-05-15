// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {SignedOverflow} from "./TypedMathDeltaTypes.sol";

/// @notice Shared integer helpers for signed delta math internals.
library TypedMathDeltaCore {
    function addDelta(uint256 x, int256 delta) internal pure returns (uint256) {
        return delta >= 0 ? x + uint256(delta) : x - magnitude(delta);
    }

    function subDelta(uint256 x, int256 delta) internal pure returns (uint256) {
        return delta >= 0 ? x - uint256(delta) : x + magnitude(delta);
    }

    function signedMul(uint256 x, int256 delta) internal pure returns (int256) {
        if (x == 0 || delta == 0) return 0;

        uint256 deltaMagnitude = magnitude(delta);
        uint256 maxMagnitude = delta > 0 ? uint256(type(int256).max) : uint256(type(int256).max) + 1;

        if (x > maxMagnitude / deltaMagnitude) revert SignedOverflow();

        uint256 product = x * deltaMagnitude;
        if (delta > 0) return int256(product);
        if (product == uint256(type(int256).max) + 1) return type(int256).min;
        return -int256(product);
    }

    function magnitude(int256 x) internal pure returns (uint256) {
        return x >= 0 ? uint256(x) : uint256(-(x + 1)) + 1;
    }
}
