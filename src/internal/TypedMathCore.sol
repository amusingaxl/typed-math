// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {DivisionByZero} from "./TypedMathTypes.sol";

/// @notice Shared integer helpers for typed fixed-point math internals.
library TypedMathCore {
    /// @dev Divides unsigned integers, truncating toward zero.
    function divDown(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return numerator / denominator;
    }

    /// @dev Divides unsigned integers, rounding half up.
    function divRoundHalfUp(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return (numerator + denominator / 2) / denominator;
    }

    /// @dev Divides unsigned integers, rounding up.
    function divUp(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }

    /// @dev Returns the unsigned integer division remainder.
    function divMod(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        return numerator % denominator;
    }
}

