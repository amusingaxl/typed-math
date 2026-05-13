// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {
    NegativeToUnsigned,
    Rad,
    Ray,
    SignedRad,
    SignedRay,
    SignedWad,
    TypedMath,
    UnsignedToSignedOverflow,
    Wad
} from "../src/TypedMath.sol";

contract TypedMathSignedTest is Test {
    function testRawSignedConversionsMultiplyByUnitScale() public pure {
        assertEq(SignedWad.unwrap(TypedMath.toSignedWad(-1)), -1e18, "raw to signed wad");
        assertEq(SignedRay.unwrap(TypedMath.toSignedRay(-1)), -1e27, "raw to signed ray");
        assertEq(SignedRad.unwrap(TypedMath.toSignedRad(-1)), -1e45, "raw to signed rad");
    }

    function testSignedWadMulAndDivRoundHalfAwayFromZero() public pure {
        SignedWad oneWei = SignedWad.wrap(1);
        SignedWad negativeOneWei = SignedWad.wrap(-1);
        SignedWad half = SignedWad.wrap(0.5e18);
        SignedWad two = SignedWad.wrap(2e18);

        assertEq(SignedWad.unwrap(oneWei * half), 1, "positive mul half");
        assertEq(SignedWad.unwrap(negativeOneWei * half), -1, "negative mul half");
        assertEq(SignedWad.unwrap(oneWei / two), 1, "positive div half");
        assertEq(SignedWad.unwrap(negativeOneWei / two), -1, "negative div half");
    }

    function testSignedRayMulAndDivRoundHalfAwayFromZero() public pure {
        SignedRay oneWei = SignedRay.wrap(1);
        SignedRay negativeOneWei = SignedRay.wrap(-1);
        SignedRay half = SignedRay.wrap(0.5e27);
        SignedRay two = SignedRay.wrap(2e27);

        assertEq(SignedRay.unwrap(oneWei * half), 1, "positive ray mul half");
        assertEq(SignedRay.unwrap(negativeOneWei * half), -1, "negative ray mul half");
        assertEq(SignedRay.unwrap(oneWei / two), 1, "positive ray div half");
        assertEq(SignedRay.unwrap(negativeOneWei / two), -1, "negative ray div half");
    }

    function testSignedDimensionalArithmeticUsesNamedHelpers() public pure {
        SignedWad twoWad = SignedWad.wrap(2e18);
        SignedRay negativeThreeRay = SignedRay.wrap(-3e27);
        SignedRad negativeSixRad = SignedRad.wrap(-6e45);

        assertEq(SignedRad.unwrap(TypedMath.mul(twoWad, negativeThreeRay)), -6e45, "signed wad ray rad");
        assertEq(SignedRad.unwrap(TypedMath.mul(negativeThreeRay, twoWad)), -6e45, "signed ray wad rad");
        assertEq(SignedWad.unwrap(TypedMath.div(negativeSixRad, negativeThreeRay)), 2e18, "signed rad ray wad");
        assertEq(SignedRay.unwrap(TypedMath.div(negativeSixRad, twoWad)), -3e27, "signed rad wad ray");
    }

    function testTypedMathExposesSignedSameUnitFunctions() public pure {
        SignedWad oneWad = SignedWad.wrap(1e18);
        SignedWad twoWad = SignedWad.wrap(2e18);
        SignedRay oneRay = SignedRay.wrap(1e27);
        SignedRay twoRay = SignedRay.wrap(2e27);
        SignedRad oneRad = SignedRad.wrap(1e45);
        SignedRad twoRad = SignedRad.wrap(2e45);

        assertEq(SignedWad.unwrap(TypedMath.add(oneWad, twoWad)), 3e18, "typed signed wad add");
        assertEq(SignedWad.unwrap(TypedMath.sub(twoWad, oneWad)), 1e18, "typed signed wad sub");
        assertEq(SignedWad.unwrap(TypedMath.mul(oneWad, twoWad)), 2e18, "typed signed wad mul");
        assertEq(SignedWad.unwrap(TypedMath.div(oneWad, twoWad)), 0.5e18, "typed signed wad div");

        assertEq(SignedRay.unwrap(TypedMath.add(oneRay, twoRay)), 3e27, "typed signed ray add");
        assertEq(SignedRay.unwrap(TypedMath.sub(twoRay, oneRay)), 1e27, "typed signed ray sub");
        assertEq(SignedRay.unwrap(TypedMath.mul(oneRay, twoRay)), 2e27, "typed signed ray mul");
        assertEq(SignedRay.unwrap(TypedMath.div(oneRay, twoRay)), 0.5e27, "typed signed ray div");

        assertEq(SignedRad.unwrap(TypedMath.add(oneRad, twoRad)), 3e45, "typed signed rad add");
        assertEq(SignedRad.unwrap(TypedMath.sub(twoRad, oneRad)), 1e45, "typed signed rad sub");
    }

    function testSignedSameUnitsCanUseMemberStyle() public pure {
        SignedWad oneWad = SignedWad.wrap(1e18);
        SignedWad twoWad = SignedWad.wrap(2e18);
        SignedRay oneRay = SignedRay.wrap(1e27);
        SignedRay twoRay = SignedRay.wrap(2e27);
        SignedRad oneRad = SignedRad.wrap(1e45);
        SignedRad twoRad = SignedRad.wrap(2e45);

        assertEq(SignedWad.unwrap(oneWad.add(twoWad)), 3e18, "member signed wad add");
        assertEq(SignedWad.unwrap(twoWad.sub(oneWad)), 1e18, "member signed wad sub");
        assertEq(SignedWad.unwrap(oneWad.mul(twoWad)), 2e18, "member signed wad mul");
        assertEq(SignedWad.unwrap(oneWad.div(twoWad)), 0.5e18, "member signed wad div");

        assertEq(SignedRay.unwrap(oneRay.add(twoRay)), 3e27, "member signed ray add");
        assertEq(SignedRay.unwrap(twoRay.sub(oneRay)), 1e27, "member signed ray sub");
        assertEq(SignedRay.unwrap(oneRay.mul(twoRay)), 2e27, "member signed ray mul");
        assertEq(SignedRay.unwrap(oneRay.div(twoRay)), 0.5e27, "member signed ray div");

        assertEq(SignedRad.unwrap(oneRad.add(twoRad)), 3e45, "member signed rad add");
        assertEq(SignedRad.unwrap(twoRad.sub(oneRad)), 1e45, "member signed rad sub");
    }

    function testSignedUnitConversions() public pure {
        SignedWad twoWad = SignedWad.wrap(2e18);
        SignedRay threeRay = SignedRay.wrap(3e27);
        SignedRad negativeFourRad = SignedRad.wrap(-4e45);

        assertEq(SignedRay.unwrap(TypedMath.toSignedRay(twoWad)), 2e27, "signed wad to ray");
        assertEq(SignedRad.unwrap(TypedMath.toSignedRad(twoWad)), 2e45, "signed wad to rad");
        assertEq(SignedRad.unwrap(TypedMath.toSignedRad(threeRay)), 3e45, "signed ray to rad");
        assertEq(SignedWad.unwrap(TypedMath.toSignedWad(threeRay)), 3e18, "signed ray to wad");
        assertEq(SignedRay.unwrap(TypedMath.toSignedRay(negativeFourRad)), -4e27, "signed rad to ray");
        assertEq(SignedWad.unwrap(TypedMath.toSignedWad(negativeFourRad)), -4e18, "signed rad to wad");
    }

    function testSignedTruncConversionsTruncateTowardZero() public pure {
        assertEq(SignedWad.unwrap(TypedMath.truncSignedWad(SignedRay.wrap(1e9 + 1))), 1, "positive trunc ray wad");
        assertEq(SignedWad.unwrap(TypedMath.truncSignedWad(SignedRay.wrap(-(1e9 + 1)))), -1, "negative trunc ray wad");
        assertEq(SignedRay.unwrap(TypedMath.truncSignedRay(SignedRad.wrap(1e18 + 1))), 1, "trunc rad ray");
        assertEq(SignedWad.unwrap(TypedMath.truncSignedWad(SignedRad.wrap(1e27 + 1))), 1, "trunc rad wad");
    }

    function testUnsignedToSignedAndBack() public pure {
        Wad wad = Wad.wrap(2e18);
        SignedWad signedWad = TypedMath.toSignedWad(wad);

        assertEq(SignedWad.unwrap(signedWad), 2e18, "wad to signed wad");
        assertEq(Wad.unwrap(TypedMath.toWad(signedWad)), 2e18, "signed wad to wad");
    }

    function testNegativeSignedWadToUnsignedReverts() public {
        vm.expectRevert(NegativeToUnsigned.selector);
        this.toUnsignedWad(SignedWad.wrap(-1));
    }

    function testTooLargeUnsignedWadToSignedReverts() public {
        vm.expectRevert(UnsignedToSignedOverflow.selector);
        this.toSignedWadFromUnsigned(Wad.wrap(uint256(type(int256).max) + 1));
    }

    function toUnsignedWad(SignedWad x) external pure returns (Wad) {
        return TypedMath.toWad(x);
    }

    function toSignedWadFromUnsigned(Wad x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(x);
    }
}
