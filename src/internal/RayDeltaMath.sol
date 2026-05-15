// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {RadDelta, RayDelta, WadDelta} from "./TypedMathDeltaTypes.sol";
import {TypedMathDeltaCore} from "./TypedMathDeltaCore.sol";
import {Ray} from "./TypedMathTypes.sol";

/// @notice Internal implementation helpers for applying signed deltas to ray values.
library RayDeltaMath {
    function addDelta(Ray x, RayDelta delta) internal pure returns (Ray) {
        return Ray.wrap(TypedMathDeltaCore.addDelta(Ray.unwrap(x), RayDelta.unwrap(delta)));
    }

    function subDelta(Ray x, RayDelta delta) internal pure returns (Ray) {
        return Ray.wrap(TypedMathDeltaCore.subDelta(Ray.unwrap(x), RayDelta.unwrap(delta)));
    }

    function mulDelta(Ray x, WadDelta delta) internal pure returns (RadDelta) {
        return RadDelta.wrap(TypedMathDeltaCore.signedMul(Ray.unwrap(x), WadDelta.unwrap(delta)));
    }
}
