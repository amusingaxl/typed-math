// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/// @title TypedMath
/// @notice Strongly typed MakerDAO-style fixed-point math for wad, ray, and rad units.
/// @dev Same-unit arithmetic is exposed through global operators. Cross-unit arithmetic
/// uses `TypedMath.mul(...)` / `TypedMath.div(...)` or member-style helpers such as
/// `wad.mul(ray)` and `rad.div(wad)` because Solidity operator overloads require the
/// second operand and return type to match the left-hand user-defined value type.

/// @notice Unsigned wad value scaled by 10**18.
type Wad is uint256;
/// @notice Unsigned ray value scaled by 10**27.
type Ray is uint256;
/// @notice Unsigned rad value scaled by 10**45.
type Rad is uint256;
/// @notice Signed wad value scaled by 10**18.
type SignedWad is int256;
/// @notice Signed ray value scaled by 10**27.
type SignedRay is int256;
/// @notice Signed rad value scaled by 10**45.
type SignedRad is int256;

// Wad scale factor, 10**18.
uint256 constant WAD = 10 ** 18;
// Ray scale factor, 10**27.
uint256 constant RAY = 10 ** 27;
// Multiplier between wad and ray units, 10**9.
uint256 constant WAD_TO_RAY = 10 ** 9;
// Multiplier between ray and rad units, 10**18.
uint256 constant RAY_TO_RAD = 10 ** 18;
// Multiplier between wad and rad units, 10**27.
uint256 constant WAD_TO_RAD = 10 ** 27;

/// @notice Raised when a division denominator is zero.
error DivisionByZero();
/// @notice Raised when an exact conversion would lose fractional precision.
error PrecisionLoss();
/// @notice Raised when converting a negative signed value to an unsigned unit.
error NegativeToUnsigned();
/// @notice Raised when converting an unsigned value larger than int256.max to a signed unit.
error UnsignedToSignedOverflow();

/// @notice Adds two wad values.
function addWad(Wad x, Wad y) pure returns (Wad) {
    return Wad.wrap(Wad.unwrap(x) + Wad.unwrap(y));
}

/// @notice Subtracts one wad value from another.
function subWad(Wad x, Wad y) pure returns (Wad) {
    return Wad.wrap(Wad.unwrap(x) - Wad.unwrap(y));
}

/// @notice Multiplies two wad values using MakerDAO half-up rounding.
/// @dev Equivalent to `(x * y + WAD / 2) / WAD`.
function mulWad(Wad x, Wad y) pure returns (Wad) {
    return Wad.wrap((Wad.unwrap(x) * Wad.unwrap(y) + WAD / 2) / WAD);
}

/// @notice Divides one wad value by another using MakerDAO half-up rounding.
/// @dev Equivalent to `(x * WAD + y / 2) / y`.
function divWad(Wad x, Wad y) pure returns (Wad) {
    uint256 yRaw = Wad.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return Wad.wrap((Wad.unwrap(x) * WAD + yRaw / 2) / yRaw);
}

/// @notice Returns true when two wad values have the same raw value.
function eqWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) == Wad.unwrap(y);
}

/// @notice Returns true when two wad values have different raw values.
function neqWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) != Wad.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) < Wad.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) <= Wad.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) > Wad.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteWad(Wad x, Wad y) pure returns (bool) {
    return Wad.unwrap(x) >= Wad.unwrap(y);
}

/// @notice Adds two ray values.
function addRay(Ray x, Ray y) pure returns (Ray) {
    return Ray.wrap(Ray.unwrap(x) + Ray.unwrap(y));
}

/// @notice Subtracts one ray value from another.
function subRay(Ray x, Ray y) pure returns (Ray) {
    return Ray.wrap(Ray.unwrap(x) - Ray.unwrap(y));
}

/// @notice Multiplies two ray values using MakerDAO half-up rounding.
/// @dev Equivalent to `(x * y + RAY / 2) / RAY`.
function mulRay(Ray x, Ray y) pure returns (Ray) {
    return Ray.wrap((Ray.unwrap(x) * Ray.unwrap(y) + RAY / 2) / RAY);
}

/// @notice Divides one ray value by another using MakerDAO half-up rounding.
/// @dev Equivalent to `(x * RAY + y / 2) / y`.
function divRay(Ray x, Ray y) pure returns (Ray) {
    uint256 yRaw = Ray.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return Ray.wrap((Ray.unwrap(x) * RAY + yRaw / 2) / yRaw);
}

/// @notice Returns true when two ray values have the same raw value.
function eqRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) == Ray.unwrap(y);
}

/// @notice Returns true when two ray values have different raw values.
function neqRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) != Ray.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) < Ray.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) <= Ray.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) > Ray.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteRay(Ray x, Ray y) pure returns (bool) {
    return Ray.unwrap(x) >= Ray.unwrap(y);
}

/// @notice Adds two rad values.
function addRad(Rad x, Rad y) pure returns (Rad) {
    return Rad.wrap(Rad.unwrap(x) + Rad.unwrap(y));
}

/// @notice Subtracts one rad value from another.
function subRad(Rad x, Rad y) pure returns (Rad) {
    return Rad.wrap(Rad.unwrap(x) - Rad.unwrap(y));
}

/// @notice Returns true when two rad values have the same raw value.
function eqRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) == Rad.unwrap(y);
}

/// @notice Returns true when two rad values have different raw values.
function neqRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) != Rad.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) < Rad.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) <= Rad.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) > Rad.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteRad(Rad x, Rad y) pure returns (bool) {
    return Rad.unwrap(x) >= Rad.unwrap(y);
}

/// @notice Multiplies a wad by a ray and returns a rad using raw integer multiplication.
/// @dev Available as `mulWadRay(wad, ray)`, `TypedMath.mul(wad, ray)`, and `wad.mul(ray)`.
function mulWadRay(Wad x, Ray y) pure returns (Rad) {
    return Rad.wrap(Wad.unwrap(x) * Ray.unwrap(y));
}

/// @notice Multiplies a ray by a wad and returns a rad using raw integer multiplication.
/// @dev Available as `mulRayWad(ray, wad)`, `TypedMath.mul(ray, wad)`, and `ray.mul(wad)`.
function mulRayWad(Ray x, Wad y) pure returns (Rad) {
    return Rad.wrap(Ray.unwrap(x) * Wad.unwrap(y));
}

/// @notice Divides a rad by a ray and returns a wad using raw integer division.
/// @dev Available as `divRadRay(rad, ray)`, `TypedMath.div(rad, ray)`, and `rad.div(ray)`.
function divRadRay(Rad x, Ray y) pure returns (Wad) {
    uint256 yRaw = Ray.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return Wad.wrap(Rad.unwrap(x) / yRaw);
}

/// @notice Divides a rad by a wad and returns a ray using raw integer division.
/// @dev Available as `divRadWad(rad, wad)`, `TypedMath.div(rad, wad)`, and `rad.div(wad)`.
function divRadWad(Rad x, Wad y) pure returns (Ray) {
    uint256 yRaw = Wad.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return Ray.wrap(Rad.unwrap(x) / yRaw);
}

/// @notice Converts wad to ray exactly by multiplying by 10**9.
function toRay(Wad x) pure returns (Ray) {
    return Ray.wrap(Wad.unwrap(x) * WAD_TO_RAY);
}

/// @notice Converts wad to rad exactly by multiplying by 10**27.
function toRad(Wad x) pure returns (Rad) {
    return Rad.wrap(Wad.unwrap(x) * WAD_TO_RAD);
}

/// @notice Converts ray to wad exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw ray value is divisible by 10**9.
function toWad(Ray x) pure returns (Wad) {
    uint256 xRaw = Ray.unwrap(x);
    if (xRaw % WAD_TO_RAY != 0) revert PrecisionLoss();
    return Wad.wrap(xRaw / WAD_TO_RAY);
}

/// @notice Converts ray to rad exactly by multiplying by 10**18.
function toRad(Ray x) pure returns (Rad) {
    return Rad.wrap(Ray.unwrap(x) * RAY_TO_RAD);
}

/// @notice Converts rad to wad exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**27.
function toWad(Rad x) pure returns (Wad) {
    uint256 xRaw = Rad.unwrap(x);
    if (xRaw % WAD_TO_RAD != 0) revert PrecisionLoss();
    return Wad.wrap(xRaw / WAD_TO_RAD);
}

/// @notice Converts rad to ray exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**18.
function toRay(Rad x) pure returns (Ray) {
    uint256 xRaw = Rad.unwrap(x);
    if (xRaw % RAY_TO_RAD != 0) revert PrecisionLoss();
    return Ray.wrap(xRaw / RAY_TO_RAD);
}

/// @notice Converts ray to wad by truncating toward zero.
function floorWad(Ray x) pure returns (Wad) {
    return Wad.wrap(Ray.unwrap(x) / WAD_TO_RAY);
}

/// @notice Converts rad to wad by truncating toward zero.
function floorWad(Rad x) pure returns (Wad) {
    return Wad.wrap(Rad.unwrap(x) / WAD_TO_RAD);
}

/// @notice Converts rad to ray by truncating toward zero.
function floorRay(Rad x) pure returns (Ray) {
    return Ray.wrap(Rad.unwrap(x) / RAY_TO_RAD);
}

/// @notice Namespaced arithmetic helpers for typed math.
/// @dev Same-unit arithmetic can be called as `TypedMath.mul(wad, wad)` or `wad.mul(wad)`.
/// Cross-unit arithmetic can be called as `TypedMath.mul(wad, ray)` or through
/// global member syntax as `wad.mul(ray)`.
library TypedMath {
    /// @notice Adds two wad values.
    function add(Wad x, Wad y) internal pure returns (Wad) {
        return addWad(x, y);
    }

    /// @notice Subtracts one wad value from another.
    function sub(Wad x, Wad y) internal pure returns (Wad) {
        return subWad(x, y);
    }

    /// @notice Multiplies two wad values using MakerDAO half-up rounding.
    function mul(Wad x, Wad y) internal pure returns (Wad) {
        return mulWad(x, y);
    }

    /// @notice Divides one wad value by another using MakerDAO half-up rounding.
    function div(Wad x, Wad y) internal pure returns (Wad) {
        return divWad(x, y);
    }

    /// @notice Multiplies a wad by a ray and returns a rad.
    function mul(Wad x, Ray y) internal pure returns (Rad) {
        return mulWadRay(x, y);
    }

    /// @notice Adds two ray values.
    function add(Ray x, Ray y) internal pure returns (Ray) {
        return addRay(x, y);
    }

    /// @notice Subtracts one ray value from another.
    function sub(Ray x, Ray y) internal pure returns (Ray) {
        return subRay(x, y);
    }

    /// @notice Multiplies two ray values using MakerDAO half-up rounding.
    function mul(Ray x, Ray y) internal pure returns (Ray) {
        return mulRay(x, y);
    }

    /// @notice Divides one ray value by another using MakerDAO half-up rounding.
    function div(Ray x, Ray y) internal pure returns (Ray) {
        return divRay(x, y);
    }

    /// @notice Multiplies a ray by a wad and returns a rad.
    function mul(Ray x, Wad y) internal pure returns (Rad) {
        return mulRayWad(x, y);
    }

    /// @notice Adds two rad values.
    function add(Rad x, Rad y) internal pure returns (Rad) {
        return addRad(x, y);
    }

    /// @notice Subtracts one rad value from another.
    function sub(Rad x, Rad y) internal pure returns (Rad) {
        return subRad(x, y);
    }

    /// @notice Divides a rad by a ray and returns a wad.
    function div(Rad x, Ray y) internal pure returns (Wad) {
        return divRadRay(x, y);
    }

    /// @notice Divides a rad by a wad and returns a ray.
    function div(Rad x, Wad y) internal pure returns (Ray) {
        return divRadWad(x, y);
    }

    /// @notice Adds two signed wad values.
    function add(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return addSignedWad(x, y);
    }

    /// @notice Subtracts one signed wad value from another.
    function sub(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return subSignedWad(x, y);
    }

    /// @notice Multiplies two signed wad values with half-away-from-zero rounding.
    function mul(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return mulSignedWad(x, y);
    }

    /// @notice Divides one signed wad value by another with half-away-from-zero rounding.
    function div(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return divSignedWad(x, y);
    }

    /// @notice Multiplies a signed wad by a signed ray and returns a signed rad.
    function mul(SignedWad x, SignedRay y) internal pure returns (SignedRad) {
        return mulSignedWadRay(x, y);
    }

    /// @notice Adds two signed ray values.
    function add(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return addSignedRay(x, y);
    }

    /// @notice Subtracts one signed ray value from another.
    function sub(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return subSignedRay(x, y);
    }

    /// @notice Multiplies two signed ray values with half-away-from-zero rounding.
    function mul(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return mulSignedRay(x, y);
    }

    /// @notice Divides one signed ray value by another with half-away-from-zero rounding.
    function div(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return divSignedRay(x, y);
    }

    /// @notice Multiplies a signed ray by a signed wad and returns a signed rad.
    function mul(SignedRay x, SignedWad y) internal pure returns (SignedRad) {
        return mulSignedRayWad(x, y);
    }

    /// @notice Adds two signed rad values.
    function add(SignedRad x, SignedRad y) internal pure returns (SignedRad) {
        return addSignedRad(x, y);
    }

    /// @notice Subtracts one signed rad value from another.
    function sub(SignedRad x, SignedRad y) internal pure returns (SignedRad) {
        return subSignedRad(x, y);
    }

    /// @notice Divides a signed rad by a signed ray and returns a signed wad.
    function div(SignedRad x, SignedRay y) internal pure returns (SignedWad) {
        return divSignedRadRay(x, y);
    }

    /// @notice Divides a signed rad by a signed wad and returns a signed ray.
    function div(SignedRad x, SignedWad y) internal pure returns (SignedRay) {
        return divSignedRadWad(x, y);
    }
}

/// @dev Returns the absolute value of a signed integer.
function _abs(int256 x) pure returns (uint256) {
    return x < 0 ? uint256(-(x + 1)) + 1 : uint256(x);
}

/// @dev Divides signed integers with half-away-from-zero rounding.
function _roundDiv(int256 numerator, int256 denominator) pure returns (int256) {
    if (denominator == 0) revert DivisionByZero();

    int256 quotient = numerator / denominator;
    int256 remainder = numerator % denominator;
    if (remainder == 0) return quotient;

    if (_abs(remainder) * 2 >= _abs(denominator)) {
        bool negative = (numerator < 0) != (denominator < 0);
        return negative ? quotient - 1 : quotient + 1;
    }

    return quotient;
}

/// @notice Adds two signed wad values.
function addSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return SignedWad.wrap(SignedWad.unwrap(x) + SignedWad.unwrap(y));
}

/// @notice Subtracts one signed wad value from another.
function subSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return SignedWad.wrap(SignedWad.unwrap(x) - SignedWad.unwrap(y));
}

/// @notice Multiplies two signed wad values with half-away-from-zero rounding.
function mulSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return SignedWad.wrap(_roundDiv(SignedWad.unwrap(x) * SignedWad.unwrap(y), int256(WAD)));
}

/// @notice Divides one signed wad value by another with half-away-from-zero rounding.
function divSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return SignedWad.wrap(_roundDiv(SignedWad.unwrap(x) * int256(WAD), SignedWad.unwrap(y)));
}

/// @notice Returns true when two signed wad values have the same raw value.
function eqSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) == SignedWad.unwrap(y);
}

/// @notice Returns true when two signed wad values have different raw values.
function neqSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) != SignedWad.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) < SignedWad.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) <= SignedWad.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) > SignedWad.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return SignedWad.unwrap(x) >= SignedWad.unwrap(y);
}

/// @notice Adds two signed ray values.
function addSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return SignedRay.wrap(SignedRay.unwrap(x) + SignedRay.unwrap(y));
}

/// @notice Subtracts one signed ray value from another.
function subSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return SignedRay.wrap(SignedRay.unwrap(x) - SignedRay.unwrap(y));
}

/// @notice Multiplies two signed ray values with half-away-from-zero rounding.
function mulSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return SignedRay.wrap(_roundDiv(SignedRay.unwrap(x) * SignedRay.unwrap(y), int256(RAY)));
}

/// @notice Divides one signed ray value by another with half-away-from-zero rounding.
function divSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return SignedRay.wrap(_roundDiv(SignedRay.unwrap(x) * int256(RAY), SignedRay.unwrap(y)));
}

/// @notice Returns true when two signed ray values have the same raw value.
function eqSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) == SignedRay.unwrap(y);
}

/// @notice Returns true when two signed ray values have different raw values.
function neqSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) != SignedRay.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) < SignedRay.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) <= SignedRay.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) > SignedRay.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return SignedRay.unwrap(x) >= SignedRay.unwrap(y);
}

/// @notice Adds two signed rad values.
function addSignedRad(SignedRad x, SignedRad y) pure returns (SignedRad) {
    return SignedRad.wrap(SignedRad.unwrap(x) + SignedRad.unwrap(y));
}

/// @notice Subtracts one signed rad value from another.
function subSignedRad(SignedRad x, SignedRad y) pure returns (SignedRad) {
    return SignedRad.wrap(SignedRad.unwrap(x) - SignedRad.unwrap(y));
}

/// @notice Returns true when two signed rad values have the same raw value.
function eqSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) == SignedRad.unwrap(y);
}

/// @notice Returns true when two signed rad values have different raw values.
function neqSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) != SignedRad.unwrap(y);
}

/// @notice Returns true when `x` is less than `y`.
function ltSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) < SignedRad.unwrap(y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
function lteSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) <= SignedRad.unwrap(y);
}

/// @notice Returns true when `x` is greater than `y`.
function gtSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) > SignedRad.unwrap(y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
function gteSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return SignedRad.unwrap(x) >= SignedRad.unwrap(y);
}

/// @notice Multiplies a signed wad by a signed ray and returns a signed rad.
/// @dev Available as `mulSignedWadRay(wad, ray)`, `TypedMath.mul(wad, ray)`, and `wad.mul(ray)`.
function mulSignedWadRay(SignedWad x, SignedRay y) pure returns (SignedRad) {
    return SignedRad.wrap(SignedWad.unwrap(x) * SignedRay.unwrap(y));
}

/// @notice Multiplies a signed ray by a signed wad and returns a signed rad.
/// @dev Available as `mulSignedRayWad(ray, wad)`, `TypedMath.mul(ray, wad)`, and `ray.mul(wad)`.
function mulSignedRayWad(SignedRay x, SignedWad y) pure returns (SignedRad) {
    return SignedRad.wrap(SignedRay.unwrap(x) * SignedWad.unwrap(y));
}

/// @notice Divides a signed rad by a signed ray and returns a signed wad.
/// @dev Available as `divSignedRadRay(rad, ray)`, `TypedMath.div(rad, ray)`, and `rad.div(ray)`.
function divSignedRadRay(SignedRad x, SignedRay y) pure returns (SignedWad) {
    int256 yRaw = SignedRay.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return SignedWad.wrap(SignedRad.unwrap(x) / yRaw);
}

/// @notice Divides a signed rad by a signed wad and returns a signed ray.
/// @dev Available as `divSignedRadWad(rad, wad)`, `TypedMath.div(rad, wad)`, and `rad.div(wad)`.
function divSignedRadWad(SignedRad x, SignedWad y) pure returns (SignedRay) {
    int256 yRaw = SignedWad.unwrap(y);
    if (yRaw == 0) revert DivisionByZero();
    return SignedRay.wrap(SignedRad.unwrap(x) / yRaw);
}

/// @dev Converts a uint256 raw value to int256 or reverts if it is too large.
function _toSigned(uint256 x) pure returns (int256) {
    if (x > uint256(type(int256).max)) revert UnsignedToSignedOverflow();
    return int256(x);
}

/// @dev Converts an int256 raw value to uint256 or reverts if it is negative.
function _toUnsigned(int256 x) pure returns (uint256) {
    if (x < 0) revert NegativeToUnsigned();
    return uint256(x);
}

/// @notice Converts an unsigned wad to a signed wad.
/// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
function toSignedWad(Wad x) pure returns (SignedWad) {
    return SignedWad.wrap(_toSigned(Wad.unwrap(x)));
}

/// @notice Converts an unsigned ray to a signed ray.
/// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
function toSignedRay(Ray x) pure returns (SignedRay) {
    return SignedRay.wrap(_toSigned(Ray.unwrap(x)));
}

/// @notice Converts an unsigned rad to a signed rad.
/// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
function toSignedRad(Rad x) pure returns (SignedRad) {
    return SignedRad.wrap(_toSigned(Rad.unwrap(x)));
}

/// @notice Converts a signed wad to an unsigned wad.
/// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
function toWad(SignedWad x) pure returns (Wad) {
    return Wad.wrap(_toUnsigned(SignedWad.unwrap(x)));
}

/// @notice Converts a signed ray to an unsigned ray.
/// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
function toRay(SignedRay x) pure returns (Ray) {
    return Ray.wrap(_toUnsigned(SignedRay.unwrap(x)));
}

/// @notice Converts a signed rad to an unsigned rad.
/// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
function toRad(SignedRad x) pure returns (Rad) {
    return Rad.wrap(_toUnsigned(SignedRad.unwrap(x)));
}

/// @notice Converts signed wad to signed ray exactly by multiplying by 10**9.
function toSignedRay(SignedWad x) pure returns (SignedRay) {
    return SignedRay.wrap(SignedWad.unwrap(x) * int256(WAD_TO_RAY));
}

/// @notice Converts signed wad to signed rad exactly by multiplying by 10**27.
function toSignedRad(SignedWad x) pure returns (SignedRad) {
    return SignedRad.wrap(SignedWad.unwrap(x) * int256(WAD_TO_RAD));
}

/// @notice Converts signed ray to signed wad exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**9.
function toSignedWad(SignedRay x) pure returns (SignedWad) {
    int256 xRaw = SignedRay.unwrap(x);
    if (xRaw % int256(WAD_TO_RAY) != 0) revert PrecisionLoss();
    return SignedWad.wrap(xRaw / int256(WAD_TO_RAY));
}

/// @notice Converts signed ray to signed rad exactly by multiplying by 10**18.
function toSignedRad(SignedRay x) pure returns (SignedRad) {
    return SignedRad.wrap(SignedRay.unwrap(x) * int256(RAY_TO_RAD));
}

/// @notice Converts signed rad to signed wad exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**27.
function toSignedWad(SignedRad x) pure returns (SignedWad) {
    int256 xRaw = SignedRad.unwrap(x);
    if (xRaw % int256(WAD_TO_RAD) != 0) revert PrecisionLoss();
    return SignedWad.wrap(xRaw / int256(WAD_TO_RAD));
}

/// @notice Converts signed rad to signed ray exactly.
/// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**18.
function toSignedRay(SignedRad x) pure returns (SignedRay) {
    int256 xRaw = SignedRad.unwrap(x);
    if (xRaw % int256(RAY_TO_RAD) != 0) revert PrecisionLoss();
    return SignedRay.wrap(xRaw / int256(RAY_TO_RAD));
}

/// @notice Converts signed ray to signed wad by truncating toward zero.
function truncSignedWad(SignedRay x) pure returns (SignedWad) {
    return SignedWad.wrap(SignedRay.unwrap(x) / int256(WAD_TO_RAY));
}

/// @notice Converts signed rad to signed wad by truncating toward zero.
function truncSignedWad(SignedRad x) pure returns (SignedWad) {
    return SignedWad.wrap(SignedRad.unwrap(x) / int256(WAD_TO_RAD));
}

/// @notice Converts signed rad to signed ray by truncating toward zero.
function truncSignedRay(SignedRad x) pure returns (SignedRay) {
    return SignedRay.wrap(SignedRad.unwrap(x) / int256(RAY_TO_RAD));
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

/// @notice Enables `wad.add(wad)`, `wad.sub(wad)`, `wad.mul(wad)`, `wad.div(wad)`, and `wad.mul(ray)`.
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

/// @notice Enables `ray.add(ray)`, `ray.sub(ray)`, `ray.mul(ray)`, `ray.div(ray)`, and `ray.mul(wad)`.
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

/// @notice Enables `rad.add(rad)`, `rad.sub(rad)`, `rad.div(ray)`, and `rad.div(wad)`.
using TypedMath for Rad global;

/// @notice Enables arithmetic and comparison operators for `SignedWad` globally.
using {
    addSignedWad as +,
    subSignedWad as -,
    mulSignedWad as *,
    divSignedWad as /,
    eqSignedWad as ==,
    neqSignedWad as !=,
    ltSignedWad as <,
    lteSignedWad as <=,
    gtSignedWad as >,
    gteSignedWad as >=
} for SignedWad global;

/// @notice Enables `signedWad.add(signedWad)`, `signedWad.sub(signedWad)`, `signedWad.mul(signedWad)`, `signedWad.div(signedWad)`, and `signedWad.mul(signedRay)`.
using TypedMath for SignedWad global;

/// @notice Enables arithmetic and comparison operators for `SignedRay` globally.
using {
    addSignedRay as +,
    subSignedRay as -,
    mulSignedRay as *,
    divSignedRay as /,
    eqSignedRay as ==,
    neqSignedRay as !=,
    ltSignedRay as <,
    lteSignedRay as <=,
    gtSignedRay as >,
    gteSignedRay as >=
} for SignedRay global;

/// @notice Enables `signedRay.add(signedRay)`, `signedRay.sub(signedRay)`, `signedRay.mul(signedRay)`, `signedRay.div(signedRay)`, and `signedRay.mul(signedWad)`.
using TypedMath for SignedRay global;

/// @notice Enables arithmetic and comparison operators for `SignedRad` globally.
using {
    addSignedRad as +,
    subSignedRad as -,
    eqSignedRad as ==,
    neqSignedRad as !=,
    ltSignedRad as <,
    lteSignedRad as <=,
    gtSignedRad as >,
    gteSignedRad as >=
} for SignedRad global;

/// @notice Enables `signedRad.add(signedRad)`, `signedRad.sub(signedRad)`, `signedRad.div(signedRay)`, and `signedRad.div(signedWad)`.
using TypedMath for SignedRad global;
