// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test, stdError} from "forge-std/Test.sol";

import {Rad, Ray, TypedMath, RAY, RAY_TO_RAD, WAD, WAD_TO_RAD, WAD_TO_RAY, Wad, WadFactor} from "../src/TypedMath.sol";

contract TypedMathBoundaryTest is Test {
    function testWadFactorMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - WAD / 2;

        assertEq(WadFactor.unwrap(WadFactor.wrap(x) * WadFactor.wrap(1)), type(uint256).max / WAD, "max factor mul");
    }

    function testWadFactorMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadFactor(type(uint256).max - WAD / 2 + 1, 1);
    }

    function testWadFactorMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadFactor(type(uint256).max / 2 + 1, 2);
    }

    function testRayMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - RAY / 2;

        assertEq(Ray.unwrap(Ray.wrap(x) * Ray.wrap(1)), type(uint256).max / RAY, "max ray mul");
    }

    function testRayMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rmulRay(type(uint256).max - RAY / 2 + 1, 1);
    }

    function testRayMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rmulRay(type(uint256).max / 2 + 1, 2);
    }

    function testWadDivMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(1))), x * WAD, "max wad div product");
    }

    function testWadDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divWad(type(uint256).max / WAD + 1, 1);
    }

    function testWadDivMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / WAD;

        assertEq(WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(y))), (x * WAD + y / 2) / y, "max wad div add");
    }

    function testWadDivFirstRoundingAdditionOverflowReverts() public {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / WAD + 1;

        vm.expectRevert(stdError.arithmeticError);
        this.divWad(x, y);
    }

    function testWadDivUpMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(WadFactor.unwrap(Wad.wrap(x).wdivUp(Wad.wrap(1))), x * WAD, "max wad div up product");
    }

    function testWadDivUpFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wdivUpWad(type(uint256).max / WAD + 1, 1);
    }

    function testRayDivMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x) / Ray.wrap(1)), x * RAY, "max ray div product");
    }

    function testRayDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rdivRay(type(uint256).max / RAY + 1, 1);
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
        this.rdivRay(x, y);
    }

    function testRayDivUpMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x).rdivUp(Ray.wrap(1))), x * RAY, "max ray div up product");
    }

    function testRayDivUpFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rdivUpRay(type(uint256).max / RAY + 1, 1);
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
        assertEq(WadFactor.unwrap(WadFactor.wrap(1) * WadFactor.wrap(WAD / 2 - 1)), 0, "factor mul below half");
        assertEq(WadFactor.unwrap(WadFactor.wrap(1) * WadFactor.wrap(WAD / 2)), 1, "factor mul half");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdiv(Wad.wrap(2 * WAD + 1))), 0, "wad div below half");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdiv(Wad.wrap(2 * WAD))), 1, "wad div half");

        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2 - 1)), 0, "ray mul below half");
        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2)), 1, "ray mul half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY + 1)), 0, "ray div below half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY)), 1, "ray div half");
    }

    function testDivUpRoundingBoundaries() public pure {
        assertEq(WadFactor.unwrap(Wad.wrap(4).wdivUp(Wad.wrap(2 * WAD))), 2, "exact wad div up");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdivUp(Wad.wrap(3 * WAD))), 1, "inexact wad div up");
        assertEq(Ray.unwrap(Ray.wrap(4).rdivUp(Ray.wrap(2 * RAY))), 2, "exact ray div up");
        assertEq(Ray.unwrap(Ray.wrap(1).rdivUp(Ray.wrap(3 * RAY))), 1, "inexact ray div up");
        assertEq(Wad.unwrap(Rad.wrap(4).divUp(Ray.wrap(2))), 2, "exact rad ray div up");
        assertEq(Wad.unwrap(Rad.wrap(1).divUp(Ray.wrap(3))), 1, "inexact rad ray div up");
        assertEq(Ray.unwrap(Rad.wrap(4).divUp(Wad.wrap(2))), 2, "exact rad wad div up");
        assertEq(Ray.unwrap(Rad.wrap(1).divUp(Wad.wrap(3))), 1, "inexact rad wad div up");
    }

    function wmulWadFactor(uint256 x, uint256 y) external pure returns (WadFactor) {
        return WadFactor.wrap(x) * WadFactor.wrap(y);
    }

    function rmulRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) * Ray.wrap(y);
    }

    function divWad(uint256 x, uint256 y) external pure returns (WadFactor) {
        return Wad.wrap(x).wdiv(Wad.wrap(y));
    }

    function rdivRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) / Ray.wrap(y);
    }

    function wdivUpWad(uint256 x, uint256 y) external pure returns (WadFactor) {
        return Wad.wrap(x).wdivUp(Wad.wrap(y));
    }

    function rdivUpRay(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x).rdivUp(Ray.wrap(y));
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
