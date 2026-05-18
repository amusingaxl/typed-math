// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {addWad, eqWad, gtWad, gteWad, ltWad, lteWad, neqWad, subWad} from "./TypedMathOperators.sol";
import {
    addWadFactor,
    eqWadFactor,
    gtWadFactor,
    gteWadFactor,
    ltWadFactor,
    lteWadFactor,
    neqWadFactor,
    subWadFactor,
    wdivDownWadFactor,
    wmulDownWadFactor
} from "./TypedMathOperators.sol";
import {
    addRay,
    eqRay,
    gtRay,
    gteRay,
    ltRay,
    lteRay,
    neqRay,
    rdivDownRay,
    rmulDownRay,
    subRay
} from "./TypedMathOperators.sol";
import {addRad, eqRad, gtRad, gteRad, ltRad, lteRad, neqRad, subRad} from "./TypedMathOperators.sol";
import {RadMath} from "./RadMath.sol";
import {RayMath} from "./RayMath.sol";
import {WadFactorMath} from "./WadFactorMath.sol";
import {WadMath} from "./WadMath.sol";

/// @title TypedMath
/// @notice Dimension-aware, strongly typed DS-Math-successor fixed-point math.
/// @dev Same-unit addition, subtraction, and comparisons are exposed through
/// global operators. Mixed-dimension arithmetic uses `TypedMath` functions or
/// member-style helpers because Solidity operator overloads cannot bind mixed
/// user-defined value types.
/// @custom:ds-math-compatible Unsigned named helpers `wmul`, `wdiv`, `rmul`,
/// and `rdiv` use the same half-up formulas as DS-Math.
/// @custom:typed-math-extension `Rad`, cross-unit helpers, down-rounding
/// operators and `*Down` helpers, unsigned `wdivUp`, `rdivUp`, and cross-unit
/// `divUp` helpers, `*DownMod` helpers, same-unit `min`/`max`, `WadFactor`,
/// member-style helpers, and conversion helpers are Typed Math extensions and
/// should not be treated as DS-Math behavior by implication.
/// @custom:overflow Solidity checked arithmetic is used throughout. Overflow and
/// underflow revert with Solidity panic errors unless a function documents a custom
/// error.
/// @custom:rounding Fixed-point factor/ray operators and `*Down` helpers
/// truncate toward zero. Named `wmul`, `wdiv`, `rmul`, and `rdiv` helpers round
/// half up. Cross-unit `rad / wad|ray` divisions truncate toward zero. `wdivUp`,
/// `rdivUp`, and cross-unit `divUp` helpers round up toward positive infinity.
/// @custom:conversions Exact narrowing conversions revert with `PrecisionLoss`.
/// Intentional lossy narrowing conversions use `truncWad` or `truncRay`.

/// @notice Unsigned wad quantity scaled by 10**18.
type Wad is uint256;
/// @notice Unsigned dimensionless wad-scale factor, scaled by 10**18.
type WadFactor is uint256;
/// @notice Unsigned ray rate, index, or price factor scaled by 10**27.
type Ray is uint256;
/// @notice Unsigned rad internal accounting quantity scaled by 10**45.
type Rad is uint256;

uint256 constant WAD = 10 ** 18;
uint256 constant RAY = 10 ** 27;
uint256 constant RAD = 10 ** 45;

uint256 constant WAD_TO_RAY = 10 ** 9;
uint256 constant RAY_TO_RAD = 10 ** 18;
uint256 constant WAD_TO_RAD = 10 ** 27;

/// @notice Raised when a division denominator is zero.
error DivisionByZero();
/// @notice Raised when an exact conversion would lose fractional precision.
error PrecisionLoss();

/// @notice Enables arithmetic and comparison operators for `Wad` globally.
using {
    addWad as +,
    subWad as -,
    eqWad as ==,
    neqWad as !=,
    ltWad as <,
    lteWad as <=,
    gtWad as >,
    gteWad as >=
} for Wad global;

/// @notice Enables member-style helpers for `Wad`.
using WadMath for Wad global;
using RadMath for Wad global;
using RayMath for Wad global;
using WadFactorMath for Wad global;

/// @notice Enables arithmetic and comparison operators for `WadFactor` globally.
using {
    addWadFactor as +,
    subWadFactor as -,
    wmulDownWadFactor as *,
    wdivDownWadFactor as /,
    eqWadFactor as ==,
    neqWadFactor as !=,
    ltWadFactor as <,
    lteWadFactor as <=,
    gtWadFactor as >,
    gteWadFactor as >=
} for WadFactor global;

/// @notice Enables member-style helpers for `WadFactor`.
using WadFactorMath for WadFactor global;
using WadMath for WadFactor global;

/// @notice Enables arithmetic and comparison operators for `Ray` globally.
using {
    addRay as +,
    subRay as -,
    rmulDownRay as *,
    rdivDownRay as /,
    eqRay as ==,
    neqRay as !=,
    ltRay as <,
    lteRay as <=,
    gtRay as >,
    gteRay as >=
} for Ray global;

/// @notice Enables member-style helpers for `Ray`.
using RayMath for Ray global;
using RadMath for Ray global;
using WadMath for Ray global;

/// @notice Enables arithmetic and comparison operators for `Rad` globally.
using {
    addRad as +,
    subRad as -,
    eqRad as ==,
    neqRad as !=,
    ltRad as <,
    lteRad as <=,
    gtRad as >,
    gteRad as >=
} for Rad global;

/// @notice Enables `rad.add(rad)`, `rad.sub(rad)`, `rad.min(rad)`, `rad.max(rad)`, `rad.div(ray)`, `rad.divUp(ray)`, `rad.div(wad)`, and `rad.divUp(wad)`.
using RadMath for Rad global;
using RayMath for Rad global;
using WadMath for Rad global;
