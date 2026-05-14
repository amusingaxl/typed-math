// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {DivisionByZero, TypedMath, Wad, WadFactor} from "../src/TypedMath.sol";

contract TypedMathWadFactorTest is Test {
    function testWadFactorConstructorsUseHumanUnits() public pure {
        assertEq(WadFactor.unwrap(TypedMath.toWadFactor(1)), 1e18, "whole factor");
        assertEq(WadFactor.unwrap(TypedMath.toWadFactor(1, 100)), 0.01e18, "fraction factor");
        assertEq(WadFactor.unwrap(TypedMath.pctToWadFactor(5)), 0.05e18, "pct factor");
        assertEq(WadFactor.unwrap(TypedMath.bpsToWadFactor(1_00)), 0.01e18, "bps factor");
        assertEq(WadFactor.unwrap(TypedMath.bpsToWadFactor(100_00)), 1e18, "full bps factor");
    }

    function testWadFactorSemanticCastsPreserveRawValue() public pure {
        Wad wad = Wad.wrap(1.25e18);
        WadFactor factor = TypedMath.toWadFactor(wad);

        assertEq(WadFactor.unwrap(factor), Wad.unwrap(wad), "wad to factor raw");
        assertEq(Wad.unwrap(TypedMath.toWad(factor)), WadFactor.unwrap(factor), "factor to wad raw");
    }

    function testWadFactorFractionRejectsZeroDenominator() public {
        vm.expectRevert(DivisionByZero.selector);
        this.toWadFactorZeroDenominator();
    }

    function testWadFactorDivisionRejectsZeroDenominator() public {
        vm.expectRevert(DivisionByZero.selector);
        this.wdivWadFactorByZero();

        vm.expectRevert(DivisionByZero.selector);
        this.wdivUpWadFactorByZero();
    }

    function testAmountFactorDivisionRejectsZeroDenominator() public {
        vm.expectRevert(DivisionByZero.selector);
        this.wdivWadByZeroFactor();

        vm.expectRevert(DivisionByZero.selector);
        this.wdivUpWadByZeroFactor();
    }

    function testWadCanBeScaledByWadFactor() public pure {
        WadFactor fivePercent = TypedMath.pctToWadFactor(5);

        assertEq(Wad.unwrap(Wad.wrap(200e18).wmul(fivePercent)), 10e18, "wad factor mul");
        assertEq(Wad.unwrap(fivePercent.wmul(Wad.wrap(200e18))), 10e18, "factor wad mul");
        assertEq(Wad.unwrap(TypedMath.wmul(fivePercent, Wad.wrap(200e18))), 10e18, "typed factor wad mul");
        assertEq(Wad.unwrap(Wad.wrap(10e18).wdiv(fivePercent)), 200e18, "wad factor div");
        assertEq(Wad.unwrap(Wad.wrap(1).wdivUp(WadFactor.wrap(2e18))), 1, "wad factor div up");
    }

    function testQuantityDivisionReturnsWadFactor() public pure {
        assertEq(WadFactor.unwrap(Wad.wrap(5e18).wdiv(Wad.wrap(2e18))), 2.5e18, "wad ratio");
        assertEq(WadFactor.unwrap(Wad.wrap(1).wdivUp(Wad.wrap(3e18))), 1, "wad ratio div up");
    }

    function testWadFactorOperatorsAndMembers() public pure {
        WadFactor one = TypedMath.toWadFactor(1);
        WadFactor half = TypedMath.toWadFactor(1, 2);

        assertEq(WadFactor.unwrap(one + half), 1.5e18, "factor add");
        assertEq(WadFactor.unwrap(one - half), 0.5e18, "factor sub");
        assertEq(WadFactor.unwrap(one * half), 0.5e18, "factor mul");
        assertEq(WadFactor.unwrap(one / TypedMath.toWadFactor(2)), 0.5e18, "factor div");
        assertEq(WadFactor.unwrap(WadFactor.wrap(1).wdivUp(WadFactor.wrap(3e18))), 1, "factor div up");
        assertTrue(half < one, "factor lt");
        assertTrue(one > half, "factor gt");
        assertEq(WadFactor.unwrap(one.min(half)), 0.5e18, "factor min");
        assertEq(WadFactor.unwrap(one.max(half)), 1e18, "factor max");
    }

    function toWadFactorZeroDenominator() external pure returns (WadFactor) {
        return TypedMath.toWadFactor(1, 0);
    }

    function wdivWadFactorByZero() external pure returns (WadFactor) {
        return WadFactor.wrap(1).wdiv(WadFactor.wrap(0));
    }

    function wdivUpWadFactorByZero() external pure returns (WadFactor) {
        return WadFactor.wrap(1).wdivUp(WadFactor.wrap(0));
    }

    function wdivWadByZeroFactor() external pure returns (Wad) {
        return Wad.wrap(1).wdiv(WadFactor.wrap(0));
    }

    function wdivUpWadByZeroFactor() external pure returns (Wad) {
        return Wad.wrap(1).wdivUp(WadFactor.wrap(0));
    }
}
