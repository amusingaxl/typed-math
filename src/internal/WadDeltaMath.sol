// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {RadDelta, RayDelta, WadDelta} from "./TypedMathDeltaTypes.sol";
import {TypedMathDeltaCore} from "./TypedMathDeltaCore.sol";
import {Rad, Ray, Wad} from "./TypedMathTypes.sol";

/// @notice Internal implementation helpers for applying signed deltas to wad values.
library WadDeltaMath {
    function addDelta(Wad x, WadDelta delta) internal pure returns (Wad) {
        return Wad.wrap(TypedMathDeltaCore.addDelta(Wad.unwrap(x), WadDelta.unwrap(delta)));
    }

    function subDelta(Wad x, WadDelta delta) internal pure returns (Wad) {
        return Wad.wrap(TypedMathDeltaCore.subDelta(Wad.unwrap(x), WadDelta.unwrap(delta)));
    }

    function mulDelta(Wad x, RayDelta delta) internal pure returns (RadDelta) {
        return RadDelta.wrap(TypedMathDeltaCore.signedMul(Wad.unwrap(x), RayDelta.unwrap(delta)));
    }
}
