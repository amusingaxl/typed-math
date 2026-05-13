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
/// @custom:typed-math-extension `Rad`, signed units, cross-unit helpers, member-style
/// helpers, and conversion helpers are Typed Math extensions and should not be treated
/// as DS-Math behavior by implication.
/// @custom:overflow Solidity checked arithmetic is used throughout. Overflow and
/// underflow revert with Solidity panic errors unless a function documents a custom
/// error.
/// @custom:rounding Unsigned fixed-point wad/ray same-unit multiplication and division
/// round half up. Signed wad/ray same-unit multiplication and division round half away
/// from zero. Cross-unit `rad / wad|ray` divisions truncate toward zero.
/// @custom:conversions Exact narrowing conversions revert with `PrecisionLoss`.
/// Intentional lossy narrowing conversions use `truncWad`, `truncRay`,
/// `truncSignedWad`, or `truncSignedRay`.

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
/// @notice Raised when converting a negative signed value to an unsigned unit.
error NegativeToUnsigned();
/// @notice Raised when converting an unsigned value larger than int256.max to a signed unit.
error UnsignedToSignedOverflow();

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

    /// @notice Divides a rad by a wad and returns a ray using raw integer division.
    function div(Rad x, Wad y) internal pure returns (Ray) {
        uint256 yRaw = Wad.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return Ray.wrap(Rad.unwrap(x) / yRaw);
    }

    /// @notice Converts an unscaled unsigned integer to wad by multiplying by 10**18.
    function toWad(uint256 x) internal pure returns (Wad) {
        return Wad.wrap(x * WAD);
    }

    /// @notice Converts an unscaled unsigned integer to ray by multiplying by 10**27.
    function toRay(uint256 x) internal pure returns (Ray) {
        return Ray.wrap(x * RAY);
    }

    /// @notice Converts an unscaled unsigned integer to rad by multiplying by 10**45.
    function toRad(uint256 x) internal pure returns (Rad) {
        return Rad.wrap(x * RAD);
    }

    /// @notice Converts wad to ray exactly by multiplying by 10**9.
    function toRay(Wad x) internal pure returns (Ray) {
        return Ray.wrap(Wad.unwrap(x) * WAD_TO_RAY);
    }

    /// @notice Converts wad to rad exactly by multiplying by 10**27.
    function toRad(Wad x) internal pure returns (Rad) {
        return Rad.wrap(Wad.unwrap(x) * WAD_TO_RAD);
    }

    /// @notice Converts ray to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw ray value is divisible by 10**9.
    function toWad(Ray x) internal pure returns (Wad) {
        uint256 xRaw = Ray.unwrap(x);
        if (xRaw % WAD_TO_RAY != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAY);
    }

    /// @notice Converts ray to rad exactly by multiplying by 10**18.
    function toRad(Ray x) internal pure returns (Rad) {
        return Rad.wrap(Ray.unwrap(x) * RAY_TO_RAD);
    }

    /// @notice Converts rad to wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**27.
    function toWad(Rad x) internal pure returns (Wad) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % WAD_TO_RAD != 0) revert PrecisionLoss();
        return Wad.wrap(xRaw / WAD_TO_RAD);
    }

    /// @notice Converts rad to ray exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw rad value is divisible by 10**18.
    function toRay(Rad x) internal pure returns (Ray) {
        uint256 xRaw = Rad.unwrap(x);
        if (xRaw % RAY_TO_RAD != 0) revert PrecisionLoss();
        return Ray.wrap(xRaw / RAY_TO_RAD);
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

    /// @notice Adds two signed wad values.
    function add(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return SignedWad.wrap(SignedWad.unwrap(x) + SignedWad.unwrap(y));
    }

    /// @notice Subtracts one signed wad value from another.
    function sub(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return SignedWad.wrap(SignedWad.unwrap(x) - SignedWad.unwrap(y));
    }

    /// @notice Multiplies two signed wad values with half-away-from-zero rounding.
    function mul(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return SignedWad.wrap(_roundDiv(SignedWad.unwrap(x) * SignedWad.unwrap(y), int256(WAD)));
    }

    /// @notice Divides one signed wad value by another with half-away-from-zero rounding.
    function div(SignedWad x, SignedWad y) internal pure returns (SignedWad) {
        return SignedWad.wrap(_roundDiv(SignedWad.unwrap(x) * int256(WAD), SignedWad.unwrap(y)));
    }

    /// @notice Returns true when two signed wad values have the same raw value.
    function eq(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) == SignedWad.unwrap(y);
    }

    /// @notice Returns true when two signed wad values have different raw values.
    function neq(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) != SignedWad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) < SignedWad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) <= SignedWad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) > SignedWad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(SignedWad x, SignedWad y) internal pure returns (bool) {
        return SignedWad.unwrap(x) >= SignedWad.unwrap(y);
    }

    /// @notice Multiplies a signed wad by a signed ray and returns a signed rad using raw integer multiplication.
    function mul(SignedWad x, SignedRay y) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedWad.unwrap(x) * SignedRay.unwrap(y));
    }

    /// @notice Adds two signed ray values.
    function add(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return SignedRay.wrap(SignedRay.unwrap(x) + SignedRay.unwrap(y));
    }

    /// @notice Subtracts one signed ray value from another.
    function sub(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return SignedRay.wrap(SignedRay.unwrap(x) - SignedRay.unwrap(y));
    }

    /// @notice Multiplies two signed ray values with half-away-from-zero rounding.
    function mul(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return SignedRay.wrap(_roundDiv(SignedRay.unwrap(x) * SignedRay.unwrap(y), int256(RAY)));
    }

    /// @notice Divides one signed ray value by another with half-away-from-zero rounding.
    function div(SignedRay x, SignedRay y) internal pure returns (SignedRay) {
        return SignedRay.wrap(_roundDiv(SignedRay.unwrap(x) * int256(RAY), SignedRay.unwrap(y)));
    }

    /// @notice Returns true when two signed ray values have the same raw value.
    function eq(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) == SignedRay.unwrap(y);
    }

    /// @notice Returns true when two signed ray values have different raw values.
    function neq(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) != SignedRay.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) < SignedRay.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) <= SignedRay.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) > SignedRay.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(SignedRay x, SignedRay y) internal pure returns (bool) {
        return SignedRay.unwrap(x) >= SignedRay.unwrap(y);
    }

    /// @notice Multiplies a signed ray by a signed wad and returns a signed rad using raw integer multiplication.
    function mul(SignedRay x, SignedWad y) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedRay.unwrap(x) * SignedWad.unwrap(y));
    }

    /// @notice Adds two signed rad values.
    function add(SignedRad x, SignedRad y) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedRad.unwrap(x) + SignedRad.unwrap(y));
    }

    /// @notice Subtracts one signed rad value from another.
    function sub(SignedRad x, SignedRad y) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedRad.unwrap(x) - SignedRad.unwrap(y));
    }

    /// @notice Returns true when two signed rad values have the same raw value.
    function eq(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) == SignedRad.unwrap(y);
    }

    /// @notice Returns true when two signed rad values have different raw values.
    function neq(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) != SignedRad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than `y`.
    function lt(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) < SignedRad.unwrap(y);
    }

    /// @notice Returns true when `x` is less than or equal to `y`.
    function lte(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) <= SignedRad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than `y`.
    function gt(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) > SignedRad.unwrap(y);
    }

    /// @notice Returns true when `x` is greater than or equal to `y`.
    function gte(SignedRad x, SignedRad y) internal pure returns (bool) {
        return SignedRad.unwrap(x) >= SignedRad.unwrap(y);
    }

    /// @notice Divides a signed rad by a signed ray and returns a signed wad using raw integer division.
    function div(SignedRad x, SignedRay y) internal pure returns (SignedWad) {
        int256 yRaw = SignedRay.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return SignedWad.wrap(SignedRad.unwrap(x) / yRaw);
    }

    /// @notice Divides a signed rad by a signed wad and returns a signed ray using raw integer division.
    function div(SignedRad x, SignedWad y) internal pure returns (SignedRay) {
        int256 yRaw = SignedWad.unwrap(y);
        if (yRaw == 0) revert DivisionByZero();
        return SignedRay.wrap(SignedRad.unwrap(x) / yRaw);
    }

    /// @notice Converts an unscaled signed integer to signed wad by multiplying by 10**18.
    function toSignedWad(int256 x) internal pure returns (SignedWad) {
        return SignedWad.wrap(x * int256(WAD));
    }

    /// @notice Converts an unscaled signed integer to signed ray by multiplying by 10**27.
    function toSignedRay(int256 x) internal pure returns (SignedRay) {
        return SignedRay.wrap(x * int256(RAY));
    }

    /// @notice Converts an unscaled signed integer to signed rad by multiplying by 10**45.
    function toSignedRad(int256 x) internal pure returns (SignedRad) {
        return SignedRad.wrap(x * int256(RAD));
    }

    /// @notice Converts an unsigned wad to a signed wad.
    /// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
    function toSignedWad(Wad x) internal pure returns (SignedWad) {
        return SignedWad.wrap(_toSigned(Wad.unwrap(x)));
    }

    /// @notice Converts an unsigned ray to a signed ray.
    /// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
    function toSignedRay(Ray x) internal pure returns (SignedRay) {
        return SignedRay.wrap(_toSigned(Ray.unwrap(x)));
    }

    /// @notice Converts an unsigned rad to a signed rad.
    /// @dev Reverts with `UnsignedToSignedOverflow` if the raw value exceeds int256.max.
    function toSignedRad(Rad x) internal pure returns (SignedRad) {
        return SignedRad.wrap(_toSigned(Rad.unwrap(x)));
    }

    /// @notice Converts a signed wad to an unsigned wad.
    /// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
    function toWad(SignedWad x) internal pure returns (Wad) {
        return Wad.wrap(_toUnsigned(SignedWad.unwrap(x)));
    }

    /// @notice Converts a signed ray to an unsigned ray.
    /// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
    function toRay(SignedRay x) internal pure returns (Ray) {
        return Ray.wrap(_toUnsigned(SignedRay.unwrap(x)));
    }

    /// @notice Converts a signed rad to an unsigned rad.
    /// @dev Reverts with `NegativeToUnsigned` if the raw value is negative.
    function toRad(SignedRad x) internal pure returns (Rad) {
        return Rad.wrap(_toUnsigned(SignedRad.unwrap(x)));
    }

    /// @notice Converts signed wad to signed ray exactly by multiplying by 10**9.
    function toSignedRay(SignedWad x) internal pure returns (SignedRay) {
        return SignedRay.wrap(SignedWad.unwrap(x) * int256(WAD_TO_RAY));
    }

    /// @notice Converts signed wad to signed rad exactly by multiplying by 10**27.
    function toSignedRad(SignedWad x) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedWad.unwrap(x) * int256(WAD_TO_RAD));
    }

    /// @notice Converts signed ray to signed wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**9.
    function toSignedWad(SignedRay x) internal pure returns (SignedWad) {
        int256 xRaw = SignedRay.unwrap(x);
        if (xRaw % int256(WAD_TO_RAY) != 0) revert PrecisionLoss();
        return SignedWad.wrap(xRaw / int256(WAD_TO_RAY));
    }

    /// @notice Converts signed ray to signed rad exactly by multiplying by 10**18.
    function toSignedRad(SignedRay x) internal pure returns (SignedRad) {
        return SignedRad.wrap(SignedRay.unwrap(x) * int256(RAY_TO_RAD));
    }

    /// @notice Converts signed rad to signed wad exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**27.
    function toSignedWad(SignedRad x) internal pure returns (SignedWad) {
        int256 xRaw = SignedRad.unwrap(x);
        if (xRaw % int256(WAD_TO_RAD) != 0) revert PrecisionLoss();
        return SignedWad.wrap(xRaw / int256(WAD_TO_RAD));
    }

    /// @notice Converts signed rad to signed ray exactly.
    /// @dev Reverts with `PrecisionLoss` unless the raw value is divisible by 10**18.
    function toSignedRay(SignedRad x) internal pure returns (SignedRay) {
        int256 xRaw = SignedRad.unwrap(x);
        if (xRaw % int256(RAY_TO_RAD) != 0) revert PrecisionLoss();
        return SignedRay.wrap(xRaw / int256(RAY_TO_RAD));
    }

    /// @notice Converts signed ray to signed wad by truncating toward zero.
    function truncSignedWad(SignedRay x) internal pure returns (SignedWad) {
        return SignedWad.wrap(SignedRay.unwrap(x) / int256(WAD_TO_RAY));
    }

    /// @notice Converts signed rad to signed wad by truncating toward zero.
    function truncSignedWad(SignedRad x) internal pure returns (SignedWad) {
        return SignedWad.wrap(SignedRad.unwrap(x) / int256(WAD_TO_RAD));
    }

    /// @notice Converts signed rad to signed ray by truncating toward zero.
    function truncSignedRay(SignedRad x) internal pure returns (SignedRay) {
        return SignedRay.wrap(SignedRad.unwrap(x) / int256(RAY_TO_RAD));
    }

    /// @dev Divides signed integers with half-away-from-zero rounding.
    function _roundDiv(int256 numerator, int256 denominator) private pure returns (int256) {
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

    /// @dev Returns the absolute value of a signed integer.
    function _abs(int256 x) private pure returns (uint256) {
        return x < 0 ? uint256(-(x + 1)) + 1 : uint256(x);
    }

    /// @dev Converts a uint256 raw value to int256 or reverts if it is too large.
    function _toSigned(uint256 x) private pure returns (int256) {
        if (x > uint256(type(int256).max)) revert UnsignedToSignedOverflow();
        return int256(x);
    }

    /// @dev Converts an int256 raw value to uint256 or reverts if it is negative.
    function _toUnsigned(int256 x) private pure returns (uint256) {
        if (x < 0) revert NegativeToUnsigned();
        return uint256(x);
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

/// @notice Adds two signed wad values.
/// @dev Solidity operator-overload shim for `SignedWad + SignedWad`; implementation lives in `TypedMath`.
function addSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one signed wad value from another.
/// @dev Solidity operator-overload shim for `SignedWad - SignedWad`; implementation lives in `TypedMath`.
function subSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two signed wad values with half-away-from-zero rounding.
/// @dev Solidity operator-overload shim for `SignedWad * SignedWad`; implementation lives in `TypedMath`.
function mulSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return TypedMath.mul(x, y);
}

/// @notice Divides one signed wad value by another with half-away-from-zero rounding.
/// @dev Solidity operator-overload shim for `SignedWad / SignedWad`; implementation lives in `TypedMath`.
function divSignedWad(SignedWad x, SignedWad y) pure returns (SignedWad) {
    return TypedMath.div(x, y);
}

/// @notice Returns true when two signed wad values have the same raw value.
/// @dev Solidity operator-overload shim for `SignedWad == SignedWad`; implementation lives in `TypedMath`.
function eqSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two signed wad values have different raw values.
/// @dev Solidity operator-overload shim for `SignedWad != SignedWad`; implementation lives in `TypedMath`.
function neqSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `SignedWad < SignedWad`; implementation lives in `TypedMath`.
function ltSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedWad <= SignedWad`; implementation lives in `TypedMath`.
function lteSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `SignedWad > SignedWad`; implementation lives in `TypedMath`.
function gtSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedWad >= SignedWad`; implementation lives in `TypedMath`.
function gteSignedWad(SignedWad x, SignedWad y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two signed ray values.
/// @dev Solidity operator-overload shim for `SignedRay + SignedRay`; implementation lives in `TypedMath`.
function addSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one signed ray value from another.
/// @dev Solidity operator-overload shim for `SignedRay - SignedRay`; implementation lives in `TypedMath`.
function subSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return TypedMath.sub(x, y);
}

/// @notice Multiplies two signed ray values with half-away-from-zero rounding.
/// @dev Solidity operator-overload shim for `SignedRay * SignedRay`; implementation lives in `TypedMath`.
function mulSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return TypedMath.mul(x, y);
}

/// @notice Divides one signed ray value by another with half-away-from-zero rounding.
/// @dev Solidity operator-overload shim for `SignedRay / SignedRay`; implementation lives in `TypedMath`.
function divSignedRay(SignedRay x, SignedRay y) pure returns (SignedRay) {
    return TypedMath.div(x, y);
}

/// @notice Returns true when two signed ray values have the same raw value.
/// @dev Solidity operator-overload shim for `SignedRay == SignedRay`; implementation lives in `TypedMath`.
function eqSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two signed ray values have different raw values.
/// @dev Solidity operator-overload shim for `SignedRay != SignedRay`; implementation lives in `TypedMath`.
function neqSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `SignedRay < SignedRay`; implementation lives in `TypedMath`.
function ltSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedRay <= SignedRay`; implementation lives in `TypedMath`.
function lteSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `SignedRay > SignedRay`; implementation lives in `TypedMath`.
function gtSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedRay >= SignedRay`; implementation lives in `TypedMath`.
function gteSignedRay(SignedRay x, SignedRay y) pure returns (bool) {
    return TypedMath.gte(x, y);
}

/// @notice Adds two signed rad values.
/// @dev Solidity operator-overload shim for `SignedRad + SignedRad`; implementation lives in `TypedMath`.
function addSignedRad(SignedRad x, SignedRad y) pure returns (SignedRad) {
    return TypedMath.add(x, y);
}

/// @notice Subtracts one signed rad value from another.
/// @dev Solidity operator-overload shim for `SignedRad - SignedRad`; implementation lives in `TypedMath`.
function subSignedRad(SignedRad x, SignedRad y) pure returns (SignedRad) {
    return TypedMath.sub(x, y);
}

/// @notice Returns true when two signed rad values have the same raw value.
/// @dev Solidity operator-overload shim for `SignedRad == SignedRad`; implementation lives in `TypedMath`.
function eqSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return TypedMath.eq(x, y);
}

/// @notice Returns true when two signed rad values have different raw values.
/// @dev Solidity operator-overload shim for `SignedRad != SignedRad`; implementation lives in `TypedMath`.
function neqSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return TypedMath.neq(x, y);
}

/// @notice Returns true when `x` is less than `y`.
/// @dev Solidity operator-overload shim for `SignedRad < SignedRad`; implementation lives in `TypedMath`.
function ltSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return TypedMath.lt(x, y);
}

/// @notice Returns true when `x` is less than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedRad <= SignedRad`; implementation lives in `TypedMath`.
function lteSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return TypedMath.lte(x, y);
}

/// @notice Returns true when `x` is greater than `y`.
/// @dev Solidity operator-overload shim for `SignedRad > SignedRad`; implementation lives in `TypedMath`.
function gtSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
    return TypedMath.gt(x, y);
}

/// @notice Returns true when `x` is greater than or equal to `y`.
/// @dev Solidity operator-overload shim for `SignedRad >= SignedRad`; implementation lives in `TypedMath`.
function gteSignedRad(SignedRad x, SignedRad y) pure returns (bool) {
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
