// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Rad, Ray, Wad} from "./TypedMath.sol";
import {RadDelta, RayDelta, SignedOverflow, WadDelta} from "./internal/TypedMathDeltaTypes.sol";
import {RadDeltaMath} from "./internal/RadDeltaMath.sol";
import {RayDeltaMath} from "./internal/RayDeltaMath.sol";
import {WadDeltaMath} from "./internal/WadDeltaMath.sol";

/// @notice Opt-in signed delta helpers for applying changes to unsigned typed math state.
/// @dev Deltas are Typed Math extensions and are not DS-Math-compatible signed
/// fixed-point values. Consumers can opt into member-style syntax with local
/// `using WadDeltaMath for Wad`, `using RayDeltaMath for Ray`, and
/// `using RadDeltaMath for Rad` declarations.
library TypedMathDelta {
    /// @notice Applies a signed wad delta to a wad value.
    function add(Wad x, WadDelta delta) internal pure returns (Wad) {
        return WadDeltaMath.addDelta(x, delta);
    }

    /// @notice Subtracts a signed wad delta from a wad value.
    function sub(Wad x, WadDelta delta) internal pure returns (Wad) {
        return WadDeltaMath.subDelta(x, delta);
    }

    /// @notice Applies a signed ray delta to a ray value.
    function add(Ray x, RayDelta delta) internal pure returns (Ray) {
        return RayDeltaMath.addDelta(x, delta);
    }

    /// @notice Subtracts a signed ray delta from a ray value.
    function sub(Ray x, RayDelta delta) internal pure returns (Ray) {
        return RayDeltaMath.subDelta(x, delta);
    }

    /// @notice Applies a signed rad delta to a rad value.
    function add(Rad x, RadDelta delta) internal pure returns (Rad) {
        return RadDeltaMath.addDelta(x, delta);
    }

    /// @notice Subtracts a signed rad delta from a rad value.
    function sub(Rad x, RadDelta delta) internal pure returns (Rad) {
        return RadDeltaMath.subDelta(x, delta);
    }

    /// @notice Multiplies a ray value by a signed wad delta and returns a signed rad delta.
    function mul(Ray x, WadDelta delta) internal pure returns (RadDelta) {
        return RayDeltaMath.mulDelta(x, delta);
    }

    /// @notice Multiplies a wad value by a signed ray delta and returns a signed rad delta.
    function mul(Wad x, RayDelta delta) internal pure returns (RadDelta) {
        return WadDeltaMath.mulDelta(x, delta);
    }
}
