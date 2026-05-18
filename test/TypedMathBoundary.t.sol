// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Test, stdError} from "forge-std/Test.sol";

import {Rad, Ray, TypedMath, RAY, RAY_TO_RAD, WAD, WAD_TO_RAD, WAD_TO_RAY, Wad, WadFactor} from "../src/TypedMath.sol";

contract TypedMathBoundaryTest is Test {
    function testWadFactorMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - WAD / 2;

        assertEq(WadFactor.unwrap(WadFactor.wrap(x).wmul(WadFactor.wrap(1))), type(uint256).max / WAD, "max factor mul");
    }

    function testWadFactorMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadFactorRound(type(uint256).max - WAD / 2 + 1, 1);
    }

    function testWadFactorMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadFactorRound(type(uint256).max / 2 + 1, 2);
    }

    function testWadFactorMulDownMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / 2;

        assertEq(WadFactor.unwrap(WadFactor.wrap(x) * WadFactor.wrap(2)), (x * 2) / WAD, "max factor mul down");
        assertEq(
            WadFactor.unwrap(WadFactor.wrap(x).wmulDown(WadFactor.wrap(2))), (x * 2) / WAD, "member factor mul down"
        );
    }

    function testWadFactorMulDownFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadFactorDown(type(uint256).max / 2 + 1, 2);
    }

    function testWadFactorScalingDownMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / 2;

        assertEq(Wad.unwrap(Wad.wrap(x).wmulDown(WadFactor.wrap(2))), (x * 2) / WAD, "max wad factor down");
        assertEq(Wad.unwrap(WadFactor.wrap(2).wmulDown(Wad.wrap(x))), (x * 2) / WAD, "max factor wad down");
    }

    function testWadFactorScalingDownFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wmulWadAmountDown(type(uint256).max / 2 + 1, 2);

        vm.expectRevert(stdError.arithmeticError);
        this.wmulFactorWadAmountDown(2, type(uint256).max / 2 + 1);
    }

    function testRayMulMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 x = type(uint256).max - RAY / 2;

        assertEq(Ray.unwrap(Ray.wrap(x).rmul(Ray.wrap(1))), type(uint256).max / RAY, "max ray mul");
    }

    function testRayMulFirstRoundingAdditionOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rmulRayRound(type(uint256).max - RAY / 2 + 1, 1);
    }

    function testRayMulFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rmulRayRound(type(uint256).max / 2 + 1, 2);
    }

    function testRayMulDownMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / 2;

        assertEq(Ray.unwrap(Ray.wrap(x) * Ray.wrap(2)), (x * 2) / RAY, "max ray mul down");
        assertEq(Ray.unwrap(Ray.wrap(x).rmulDown(Ray.wrap(2))), (x * 2) / RAY, "member ray mul down");
    }

    function testRayMulDownFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rmulRayDown(type(uint256).max / 2 + 1, 2);
    }

    function testWadDivMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(1))), x * WAD, "max wad div product");
    }

    function testWadDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.divWad(type(uint256).max / WAD + 1, 1);
    }

    function testWadDivDownMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(WadFactor.unwrap(Wad.wrap(x).wdivDown(Wad.wrap(1))), x * WAD, "max wad div down product");
    }

    function testWadDivDownFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wdivDownWad(type(uint256).max / WAD + 1, 1);
    }

    function testWadDivDownModMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;
        uint256 y = 3;

        assertEq(Wad.wrap(x).wdivDownMod(Wad.wrap(y)), (x * WAD) % y, "max wad down mod product");
    }

    function testWadDivDownModFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wdivDownModWad(type(uint256).max / WAD + 1, 1);
    }

    function testWadFactorDivDownMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;

        assertEq(WadFactor.unwrap(WadFactor.wrap(x) / WadFactor.wrap(1)), x * WAD, "max factor div down product");
    }

    function testWadFactorDivDownFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wdivDownWadFactor(type(uint256).max / WAD + 1, 1);
    }

    function testWadFactorDivDownModMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / WAD;
        uint256 y = 3;

        assertEq(WadFactor.wrap(x).wdivDownMod(WadFactor.wrap(y)), (x * WAD) % y, "max factor down mod product");
    }

    function testWadFactorDivDownModFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wdivDownModWadFactor(type(uint256).max / WAD + 1, 1);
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

        assertEq(Ray.unwrap(Ray.wrap(x) / Ray.wrap(1)), x * RAY, "max ray div down product");
        assertEq(Ray.unwrap(Ray.wrap(x).rdiv(Ray.wrap(1))), x * RAY, "max ray div product");
    }

    function testRayDivFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rdivRayDown(type(uint256).max / RAY + 1, 1);

        vm.expectRevert(stdError.arithmeticError);
        this.rdivRayRound(type(uint256).max / RAY + 1, 1);
    }

    function testRayDivDownModMaxSuccessfulBeforeProductOverflow() public pure {
        uint256 x = type(uint256).max / RAY;
        uint256 y = 7;

        assertEq(Ray.wrap(x).rdivDownMod(Ray.wrap(y)), (x * RAY) % y, "max ray down mod product");
    }

    function testRayDivDownModFirstProductOverflowReverts() public {
        vm.expectRevert(stdError.arithmeticError);
        this.rdivDownModRay(type(uint256).max / RAY + 1, 1);
    }

    function testRayDivMaxSuccessfulBeforeRoundingAdditionOverflow() public pure {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / RAY;

        assertEq(Ray.unwrap(Ray.wrap(x).rdiv(Ray.wrap(y))), (x * RAY + y / 2) / y, "max ray div add");
    }

    function testRayDivFirstRoundingAdditionOverflowReverts() public {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / RAY + 1;

        vm.expectRevert(stdError.arithmeticError);
        this.rdivRayRound(x, y);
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
        assertEq(WadFactor.unwrap(WadFactor.wrap(1) * WadFactor.wrap(WAD / 2 - 1)), 0, "factor op mul below half");
        assertEq(WadFactor.unwrap(WadFactor.wrap(1) * WadFactor.wrap(WAD / 2)), 0, "factor op mul half down");
        assertEq(WadFactor.unwrap(WadFactor.wrap(1).wmul(WadFactor.wrap(WAD / 2))), 1, "factor wmul half");
        assertEq(WadFactor.unwrap(WadFactor.wrap(1).wmulDown(WadFactor.wrap(WAD / 2))), 0, "factor wmul down half");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdiv(Wad.wrap(2 * WAD + 1))), 0, "wad div below half");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdiv(Wad.wrap(2 * WAD))), 1, "wad div half");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdivDown(Wad.wrap(2 * WAD))), 0, "wad div down half");

        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2 - 1)), 0, "ray op mul below half");
        assertEq(Ray.unwrap(Ray.wrap(1) * Ray.wrap(RAY / 2)), 0, "ray op mul half down");
        assertEq(Ray.unwrap(Ray.wrap(1).rmul(Ray.wrap(RAY / 2))), 1, "ray rmul half");
        assertEq(Ray.unwrap(Ray.wrap(1).rmulDown(Ray.wrap(RAY / 2))), 0, "ray rmul down half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY + 1)), 0, "ray op div below half");
        assertEq(Ray.unwrap(Ray.wrap(1) / Ray.wrap(2 * RAY)), 0, "ray op div half down");
        assertEq(Ray.unwrap(Ray.wrap(1).rdiv(Ray.wrap(2 * RAY))), 1, "ray rdiv half");
        assertEq(Ray.unwrap(Ray.wrap(1).rdivDown(Ray.wrap(2 * RAY))), 0, "ray rdiv down half");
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

    function wmulWadFactorRound(uint256 x, uint256 y) external pure returns (WadFactor) {
        return WadFactor.wrap(x).wmul(WadFactor.wrap(y));
    }

    function wmulWadFactorDown(uint256 x, uint256 y) external pure returns (WadFactor) {
        return WadFactor.wrap(x) * WadFactor.wrap(y);
    }

    function wmulWadAmountDown(uint256 x, uint256 y) external pure returns (Wad) {
        return Wad.wrap(x).wmulDown(WadFactor.wrap(y));
    }

    function wmulFactorWadAmountDown(uint256 x, uint256 y) external pure returns (Wad) {
        return WadFactor.wrap(x).wmulDown(Wad.wrap(y));
    }

    function rmulRayRound(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x).rmul(Ray.wrap(y));
    }

    function rmulRayDown(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) * Ray.wrap(y);
    }

    function divWad(uint256 x, uint256 y) external pure returns (WadFactor) {
        return Wad.wrap(x).wdiv(Wad.wrap(y));
    }

    function wdivDownWad(uint256 x, uint256 y) external pure returns (WadFactor) {
        return Wad.wrap(x).wdivDown(Wad.wrap(y));
    }

    function wdivDownModWad(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.wrap(x).wdivDownMod(Wad.wrap(y));
    }

    function wdivDownWadFactor(uint256 x, uint256 y) external pure returns (WadFactor) {
        return WadFactor.wrap(x) / WadFactor.wrap(y);
    }

    function wdivDownModWadFactor(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.wrap(x).wdivDownMod(WadFactor.wrap(y));
    }

    function rdivRayRound(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x).rdiv(Ray.wrap(y));
    }

    function rdivRayDown(uint256 x, uint256 y) external pure returns (Ray) {
        return Ray.wrap(x) / Ray.wrap(y);
    }

    function rdivDownModRay(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.wrap(x).rdivDownMod(Ray.wrap(y));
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
