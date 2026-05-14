// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/// @title TypedMath
/// @notice Strongly typed DS-Math-successor fixed-point math for wad, ray, and rad units.
/// @dev Same-unit arithmetic is exposed through global operators. Cross-unit arithmetic
/// uses `TypedMath.mul(...)` / `TypedMath.div(...)` or member-style helpers such as
/// `wad.mul(ray)` and `rad.div(wad)` because Solidity operator overloads require the
/// second operand and return type to match the left-hand user-defined value type.
/// @custom:ds-math-compatible Unsigned `Wad * Wad`, `Wad / Wad`, `Ray * Ray`, and
/// `Ray / Ray` use the same half-up formulas as DS-Math `wmul`, `wdiv`, `rmul`,
/// and `rdiv`.
/// @custom:typed-math-extension `Rad`, cross-unit helpers, unsigned `divUp`
/// helpers, same-unit `min`/`max` helpers, member-style helpers, and conversion
/// helpers are Typed Math extensions and should not be treated as DS-Math
/// behavior by implication.
/// @custom:overflow Solidity checked arithmetic is used throughout. Overflow and
/// underflow revert with Solidity panic errors unless a function documents a custom
/// error.
/// @custom:rounding Fixed-point wad/ray same-unit multiplication and division
/// round half up. Cross-unit `rad / wad|ray` divisions truncate toward zero.
/// `divUp` helpers round up toward positive infinity.
/// @custom:conversions Exact narrowing conversions revert with `PrecisionLoss`.
/// Intentional lossy narrowing conversions use `truncWad` or `truncRay`.

/// @notice Unsigned wad value scaled by 10**18.
type Wad is uint256;
/// @notice Unsigned ray value scaled by 10**27.
type Ray is uint256;
/// @notice Unsigned rad value scaled by 10**45.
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

/// @notice Namespaced arithmetic, comparison, and conversion helpers for typed math.
/// @dev Same-unit arithmetic can be called as `TypedMath.mul(wad, wad)` or `wad.mul(wad)`.
/// Cross-unit arithmetic can be called as `TypedMath.mul(wad, ray)` or through
/// global member syntax as `wad.mul(ray)`.
library TypedMath {
    /// @notice Adds two wad values.
    function add(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) + Wad.unwrap(y));
    }

    /// @notice Subtracts one wad value from another.
    function sub(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(Wad.unwrap(x) - Wad.unwrap(y));
    }

    /// @notice Multiplies two wad values using MakerDAO half-up rounding.
    /// @dev Equivalent to `(x * y + WAD / 2) / WAD`.
    function mul(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap((Wad.unwrap(x) * Wad.unwrap(y) + WAD / 2) / WAD);
    }

    /// @notice Divides one wad value by another using MakerDAO half-up rounding.
    /// @dev Equivalent to `(x * WAD + y / 2) / y`.
    function div(Wad x, Wad y) internal pure returns (Wad) {
        uint256 yRaw = Wad.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Wad.wrap((Wad.unwrap(x) * WAD + yRaw / 2) / yRaw);
    }

    /// @notice Divides one wad value by another, rounding up toward positive infinity.
    /// @dev Equivalent to `ceil((x * WAD) / y)`.
    function divUp(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.wrap(_ceilDiv(Wad.unwrap(x) * WAD, Wad.unwrap(y)));
    }

    /// @notice Returns the smaller of two wad values.
    function min(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) <= Wad.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two wad values.
    function max(Wad x, Wad y) internal pure returns (Wad) {
        return Wad.unwrap(x) >= Wad.unwrap(y) ? x : y;
    }

    /// @notice Returns true when two wad values have the same raw value.
    function eq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) == Wad.unwrap(y);
    }

    /// @notice Returns true when two wad values have different raw values.
    function neq(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) != Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) < Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) <= Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) > Wad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Wad x, Wad y) internal pure returns (bool) {
        return Wad.unwrap(x) >= Wad.unwrap(y);
    }

    /// @notice Multiplies a wad by a ray and returns a rad using raw integer multiplication.
    function mul(Wad x, Ray y) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * Ray.unwrap(y));
    }

    /// @notice Adds two ray values.
    function add(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) + Ray.unwrap(y));
    }

    /// @notice Subtracts one ray value from another.
    function sub(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(Ray.unwrap(x) - Ray.unwrap(y));
    }

    /// @notice Multiplies two ray values using MakerDAO half-up rounding.
    /// @dev Equivalent to `(x * y + RAY / 2) / RAY`.
    function mul(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap((Ray.unwrap(x) * Ray.unwrap(y) + RAY / 2) / RAY);
    }

    /// @notice Divides one ray value by another using MakerDAO half-up rounding.
    /// @dev Equivalent to `(x * RAY + y / 2) / y`.
    function div(Ray x, Ray y) internal pure returns (Ray) {
        uint256 yRaw = Ray.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Ray.wrap((Ray.unwrap(x) * RAY + yRaw / 2) / yRaw);
    }

    /// @notice Divides one ray value by another, rounding up toward positive infinity.
    /// @dev Equivalent to `ceil((x * RAY) / y)`.
    function divUp(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.wrap(_ceilDiv(Ray.unwrap(x) * RAY, Ray.unwrap(y)));
    }

    /// @notice Returns the smaller of two ray values.
    function min(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) <= Ray.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two ray values.
    function max(Ray x, Ray y) internal pure returns (Ray) {
        return Ray.unwrap(x) >= Ray.unwrap(y) ? x : y;
    }

    /// @notice Returns true when two ray values have the same raw value.
    function eq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) == Ray.unwrap(y);
    }

    /// @notice Returns true when two ray values have different raw values.
    function neq(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) != Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) < Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) <= Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) > Ray.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Ray x, Ray y) internal pure returns (bool) {
        return Ray.unwrap(x) >= Ray.unwrap(y);
    }

    /// @notice Multiplies a ray by a wad and returns a rad using raw integer multiplication.
    function mul(Ray x, Wad y) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * Wad.unwrap(y));
    }

    /// @notice Adds two rad values.
    function add(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) + Rad.unwrap(y));
    }

    /// @notice Subtracts one rad value from another.
    function sub(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.wrap(Rad.unwrap(x) - Rad.unwrap(y));
    }

    /// @notice Returns the smaller of two rad values.
    function min(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) <= Rad.unwrap(y) ? x : y;
    }

    /// @notice Returns the larger of two rad values.
    function max(Rad x, Rad y) internal pure returns (Rad) {
        return Rad.unwrap(x) >= Rad.unwrap(y) ? x : y;
    }

    /// @notice Returns true when two rad values have the same raw value.
    function eq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) == Rad.unwrap(y);
    }

    /// @notice Returns true when two rad values have different raw values.
    function neq(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) != Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) < Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) <= Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) > Rad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(Rad x, Rad y) internal pure returns (bool) {
        return Rad.unwrap(x) >= Rad.unwrap(y);
    }

    /// @notice Divides a rad by a ray and returns a wad using raw integer division.
    function div(Rad x, Ray y) internal pure returns (Wad) {
        uint256 yRaw = Ray.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Wad.wrap(Rad.unwrap(x) / yRaw);
    }

    /// @notice Divides a rad by a ray and returns a wad, rounding up toward positive infinity.
    function divUp(Rad x, Ray y) internal pure returns (Wad) {
        return Wad.wrap(_ceilDiv(Rad.unwrap(x), Ray.unwrap(y)));
    }

    /// @notice Divides a rad by a wad and returns a ray using raw integer division.
    function div(Rad x, Wad y) internal pure returns (Ray) {
        uint256 yRaw = Wad.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Ray.wrap(Rad.unwrap(x) / yRaw);
    }

    /// @notice Divides a rad by a wad and returns a ray, rounding up toward positive infinity.
    function divUp(Rad x, Wad y) internal pure returns (Ray) {
        return Ray.wrap(_ceilDiv(Rad.unwrap(x), Wad.unwrap(y)));
    }

    /// @notice Converts an unscaled unsigned integer to wad by multiplying by 10**18.
    function toWad(uint256 x) internal pure returns (Wad) {
        return Wad.wrap(x * WAD);
    }

    /// @notice Converts ray to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw ray value is divisible by 10**9.
    function toWad(Ray x) internal pure returns (Wad) {
        uint256 xRaw = Ray.unwrap(x);
        if (xRaw % WAD_TO_RAY != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAY);
    }

    /// @notice Converts rad to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**27.
    function toWad(Rad x) internal pure returns (Wad) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % WAD_TO_RAD != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAD);
    }

    /// @notice Converts an unscaled unsigned integer to ray by multiplying by 10**27.
    function toRay(uint256 x) internal pure returns (Ray) {
        return Ray.wrap(x * RAY);
    }

    /// @notice Converts wad to ray exactly by multiplying by 10**9.
    function toRay(Wad x) internal pure returns (Ray) {
        return Ray.wrap(Wad.unwrap(x) * WAD_TO_RAY);
    }

    /// @notice Converts rad to ray exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**18.
    function toRay(Rad x) internal pure returns (Ray) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % RAY_TO_RAD != 0) revert PrecisionLoss();
        return Ray.wrap(xRaw / RAY_TO_RAD);
    }

    /// @notice Converts an unscaled unsigned integer to rad by multiplying by 10**45.
    function toRad(uint256 x) internal pure returns (Rad) {
        return Rad.wrap(x * RAD);
    }

    /// @notice Converts wad to rad exactly by multiplying by 10**27.
    function toRad(Wad x) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * WAD_TO_RAD);
    }

    /// @notice Converts ray to rad exactly by multiplying by 10**18.
    function toRad(Ray x) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * RAY_TO_RAD);
    }

    /// @notice Converts ray to wad by truncating toward zero.
    function truncWad(Ray x) internal pure returns (Wad) {
        return Wad.wrap(Ray.unwrap(x) / WAD_TO_RAY);
    }

    /// @notice Converts rad to wad by truncating toward zero.
    function truncWad(Rad x) internal pure returns (Wad) {
        return Wad.wrap(Rad.unwrap(x) / WAD_TO_RAD);
    }

    /// @notice Converts rad to ray by truncating toward zero.
    function truncRay(Rad x) internal pure returns (Ray) {
        return Ray.wrap(Rad.unwrap(x) / RAY_TO_RAD);
    }

    /// @dev Divides unsigned integers, rounding up.
    function _ceilDiv(uint256 numerator, uint256 denominator) private pure returns (uint256) {
        if (denominator == 0) revert DivisionByZero();

        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }
}

/// @notice Adds two wad values.
/// @dev Solidity operator-overload shim for `Wad + Wad`; implementation lives in `TypedMath`.
function addWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one wad value from another.
/// @dev Solidity operator-overload shim for `Wad - Wad`; implementation lives in `TypedMath`.
function subWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two wad values using MakerDAO half-up rounding.
/// @dev Solidity operator-overload shim for `Wad * Wad`; implementation lives in `TypedMath`.
function mulWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.mul(x, y);
}

/// @notice Divides one wad value by another using MakerDAO half-up rounding.
/// @dev Solidity operator-overload shim for `Wad / Wad`; implementation lives in `TypedMath`.
function divWad(Wad x, Wad y) pure returns (Wad) {
    return TypedMath.div(x, y);
}

/// @notice Returns true when two wad values have the same raw value.
/// @dev Solidity operator-overload shim for `Wad == Wad`; implementation lives in `TypedMath`.
function eqWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two wad values have different raw values.
/// @dev Solidity operator-overload shim for `Wad != Wad`; implementation lives in `TypedMath`.
function neqWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Wad < Wad`; implementation lives in `TypedMath`.
function ltWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad <= Wad`; implementation lives in `TypedMath`.
function lteWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Wad > Wad`; implementation lives in `TypedMath`.
function gtWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Wad >= Wad`; implementation lives in `TypedMath`.
function gteWad(Wad x, Wad y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two ray values.
/// @dev Solidity operator-overload shim for `Ray + Ray`; implementation lives in `TypedMath`.
function addRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one ray value from another.
/// @dev Solidity operator-overload shim for `Ray - Ray`; implementation lives in `TypedMath`.
function subRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two ray values using MakerDAO half-up rounding.
/// @dev Solidity operator-overload shim for `Ray * Ray`; implementation lives in `TypedMath`.
function mulRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.mul(x, y);
}

/// @notice Divides one ray value by another using MakerDAO half-up rounding.
/// @dev Solidity operator-overload shim for `Ray / Ray`; implementation lives in `TypedMath`.
function divRay(Ray x, Ray y) pure returns (Ray) {
    return TypedMath.div(x, y);
}

/// @notice Returns true when two ray values have the same raw value.
/// @dev Solidity operator-overload shim for `Ray == Ray`; implementation lives in `TypedMath`.
function eqRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two ray values have different raw values.
/// @dev Solidity operator-overload shim for `Ray != Ray`; implementation lives in `TypedMath`.
function neqRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Ray < Ray`; implementation lives in `TypedMath`.
function ltRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray <= Ray`; implementation lives in `TypedMath`.
function lteRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Ray > Ray`; implementation lives in `TypedMath`.
function gtRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Ray >= Ray`; implementation lives in `TypedMath`.
function gteRay(Ray x, Ray y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two rad values.
/// @dev Solidity operator-overload shim for `Rad + Rad`; implementation lives in `TypedMath`.
function addRad(Rad x, Rad y) pure returns (Rad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one rad value from another.
/// @dev Solidity operator-overload shim for `Rad - Rad`; implementation lives in `TypedMath`.
function subRad(Rad x, Rad y) pure returns (Rad) {
    return TypedMath.sub(x, y);
}

/// @notice Returns true when two rad values have the same raw value.
/// @dev Solidity operator-overload shim for `Rad == Rad`; implementation lives in `TypedMath`.
function eqRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two rad values have different raw values.
/// @dev Solidity operator-overload shim for `Rad != Rad`; implementation lives in `TypedMath`.
function neqRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `Rad < Rad`; implementation lives in `TypedMath`.
function ltRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad <= Rad`; implementation lives in `TypedMath`.
function lteRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `Rad > Rad`; implementation lives in `TypedMath`.
function gtRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `Rad >= Rad`; implementation lives in `TypedMath`.
function gteRad(Rad x, Rad y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Enables arithmetic and comparison operators for `Wad` globally.
using {
    addWad as +,
    subWad as -,
    mulWad as *,
    divWad as /,
    eqWad as ==,
    neqWad as !=,
    ltWad as <,
    lteWad as <=,
    gtWad as >,
    gteWad as >=
} for Wad global;

/// @notice Enables `wad.add(wad)`, `wad.sub(wad)`, `wad.mul(wad)`, `wad.div(wad)`, `wad.divUp(wad)`, `wad.min(wad)`, `wad.max(wad)`, and `wad.mul(ray)`.
using TypedMath for Wad global;

/// @notice Enables arithmetic and comparison operators for `Ray` globally.
using {
    addRay as +,
    subRay as -,
    mulRay as *,
    divRay as /,
    eqRay as ==,
    neqRay as !=,
    ltRay as <,
    lteRay as <=,
    gtRay as >,
    gteRay as >=
} for Ray global;

/// @notice Enables `ray.add(ray)`, `ray.sub(ray)`, `ray.mul(ray)`, `ray.div(ray)`, `ray.divUp(ray)`, `ray.min(ray)`, `ray.max(ray)`, and `ray.mul(wad)`.
using TypedMath for Ray global;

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
using TypedMath for Rad global;
