// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test, stdError} from "forge-std/Test.sol";

import {Rad, Ray, TypedMath, RAY, RAY_TO_RAD, WAD, WAD_TO_RAD, WAD_TO_RAY, Wad} from "../src/TypedMath.sol";

contract TypedMathBoundaryTest is Test {
    function testWadMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - WAD / 2;

        assertEq(Wad.unwrap(Wad.wrap(x) * Wad.wrap(1)), type(uint256).max / WAD, "max wad mul");
    }

    function testWadMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.mulWad(type(uint256).max - WAD / 2 + 1, 1);
    }

    function testWadMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.mulWad(type(uint256).max / 2 + 1, 2);
    }

    function testRayMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - RAY / 2;

        assertEq(Ray.unwrap(Ray.wrap(x) * Ray.wrap(1)), type(uint256).max / RAY, "max ray mul");
    }

    function testRayMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.mulRay(type(uint256).max - RAY / 2 + 1, 1);
    }

    function testRayMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.mulRay(type(uint256).max / 2 + 1, 2);
    }

    function testWadDivMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(Wad.unwrap(Wad.wrap(x) / Wad.wrap(1)), x * WAD, "max wad div product");
    }

    function testWadDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divWad(type(uint256).max / WAD + 1, 1);
    }

    function testWadDivMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / WAD;

        assertEq(Wad.unwrap(Wad.wrap(x) / Wad.wrap(y)), (x * WAD + y / 2) / y, "max wad div add");
    }

    function testWadDivFirstRoundingAdditionOverflowReverts() public {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / WAD + 1;

        vm.expectRevert(stdError.arithmeticError);
        this.divWad(x, y);
    }

    function testWadDivUpMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(Wad.unwrap(Wad.wrap(x).divUp(Wad.wrap(1))), x * WAD, "max wad div up product");
    }

    function testWadDivUpFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divUpWad(type(uint256).max / WAD + 1, 1);
    }

    function testRayDivMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x) / Ray.wrap(1)), x * RAY, "max ray div product");
    }

    function testRayDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divRay(type(uint256).max / RAY + 1, 1);
    }

    function testRayDivMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x) / Ray.wrap(y)), (x * RAY + y / 2) / y, "max ray div add");
    }

    function testRayDivFirstRoundingAdditionOverflowReverts() public {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / RAY + 1;

        vm.expectRevert(stdError.arithmeticError);
        this.divRay(x, y);
    }

    function testRayDivUpMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x).divUp(Ray.wrap(1))), x * RAY, "max ray div up product");
    }

    function testRayDivUpFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divUpRay(type(uint256).max / RAY + 1, 1);
    }

    function testUnsignedConversionMaxValues() public pure {
        uint256 maxWadToRay = type(uint256).max / WAD_TO_RAY;
        uint256 maxWadToRad = type(uint256).max / WAD_TO_RAD;
        uint256 maxRayToRad = type(uint256).max / RAY_TO_RAD;

        assertEq(Ray.unwrap(TypedMath.toRay(Wad.wrap(maxWadToRay))), maxWadToRay * WAD_TO_RAY, "max wad ray");
        assertEq(Rad.unwrap(TypedMath.toRad(Wad.wrap(maxWadToRad))), maxWadToRad * WAD_TO_RAD, "max wad rad");
        assertEq(Rad.unwrap(TypedMath.toRad(Ray.wrap(maxRayToRad))), maxRayToRad * RAY_TO_RAD, "max ray rad");
    }

    function testUnsignedConversionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.toRayFromWad(type(uint256).max / WAD_TO_RAY + 1);

        vm.expectRevert(stdError.arithmeticError);
        this.toRadFromWad(type(uint256).max / WAD_TO_RAD + 1);

        vm.expectRevert(stdError.arithmeticError);
        this.toRadFromRay(type(uint256).max / RAY_TO_RAD + 1);
    }

    function testUnsignedHalfRoundingBoundaries() public pure {
        assertEq(Wad.unwrap(Wad.wrap(1) * Wad.wrap(WAD / 2 - 1)), 0, "wad mul below half");
        assertEq(Wad.unwrap(Wad.wrap(1) * Wad.wrap(WAD / 2)), 1, "wad mul half");
        assertEq(Wad.unwrap(Wad.wrap(1) / Wad.wrap(2 * WAD + 1)), 0, "wad div below half");
        assertEq(Wad.unwrap(Wad.wrap(1) / Wad.wrap(2 * WAD)), 1, "wad div half");

        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2 - 1)), 0, "ray mul below half");
        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2)), 1, "ray mul half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY + 1)), 0, "ray div below half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY)), 1, "ray div half");
    }

    function testDivUpRoundingBoundaries() public pure {
        assertEq(Wad.unwrap(Wad.wrap(4).divUp(Wad.wrap(2 * WAD))), 2, "exact wad div up");
        assertEq(Wad.unwrap(Wad.wrap(1).divUp(Wad.wrap(3 * WAD))), 1, "inexact wad div up");
        assertEq(Ray.unwrap(Ray.wrap(4).divUp(Ray.wrap(2 * RAY))), 2, "exact ray div up");
        assertEq(Ray.unwrap(Ray.wrap(1).divUp(Ray.wrap(3 * RAY))), 1, "inexact ray div up");
        assertEq(Wad.unwrap(Rad.wrap(4).divUp(Ray.wrap(2))), 2, "exact rad ray div up");
        assertEq(Wad.unwrap(Rad.wrap(1).divUp(Ray.wrap(3))), 1, "inexact rad ray div up");
        assertEq(Ray.unwrap(Rad.wrap(4).divUp(Wad.wrap(2))), 2, "exact rad wad div up");
        assertEq(Ray.unwrap(Rad.wrap(1).divUp(Wad.wrap(3))), 1, "inexact rad wad div up");
    }

    function mulWad(uint256 x, uint256 y) external pure returns (Wad) {
        return Wad.wrap(x) * Wad.wrap(y);
    }

    function mulRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) * Ray.wrap(y);
    }

    function divWad(uint256 x, uint256 y) external pure returns (Wad) {
        return Wad.wrap(x) / Wad.wrap(y);
    }

    function divRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) / Ray.wrap(y);
    }

    function divUpWad(uint256 x, uint256 y) external pure returns (Wad) {
        return Wad.wrap(x).divUp(Wad.wrap(y));
    }

    function divUpRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x).divUp(Ray.wrap(y));
    }

    function toRayFromWad(uint256 x) external pure returns (Ray) {
        return TypedMath.toRay(Wad.wrap(x));
    }

    function toRadFromWad(uint256 x) external pure returns (Rad) {
        return TypedMath.toRad(Wad.wrap(x));
    }

    function toRadFromRay(uint256 x) external pure returns (Rad) {
        return TypedMath.toRad(Ray.wrap(x));
    }
}
