// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {RadDelta} from "./TypedMathDeltaTypes.sol";
import {TypedMathDeltaCore} from "./TypedMathDeltaCore.sol";
import {Rad} from "./TypedMathTypes.sol";

/// @notice Internal implementation helpers for applying signed deltas to rad values.
library RadDeltaMath {
    function addDelta(Rad x, RadDelta delta) internal pure returns (Rad) {
        return Rad.wrap(TypedMathDeltaCore.addDelta(Rad.unwrap(x), RadDelta.unwrap(delta)));
    }

    function subDelta(Rad x, RadDelta delta) internal pure returns (Rad) {
        return Rad.wrap(TypedMathDeltaCore.subDelta(Rad.unwrap(x), RadDelta.unwrap(delta)));
    }
}
