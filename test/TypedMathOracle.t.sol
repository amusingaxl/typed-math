// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PrecisionLoss, Rad, Ray, TypedMath, Wad} from "../src/TypedMath.sol";

contract TypedMathOracleTest is Test {
    uint256 internal oracleCases;
    string internal json;

    function setUp() public {
        oracleCases = vm.envOr("TYPED_MATH_ORACLE_CASES", uint256(16));

        string[] memory command = new string[](6);
        command[0] = "python3";
        command[1] = "tools/generate_typed_math_vectors.py";
        command[2] = "--seed";
        command[3] = vm.envOr("TYPED_MATH_ORACLE_SEED", string("typed-math-oracle"));
        command[4] = "--cases";
        command[5] = vm.toString(oracleCases);

        json = string(vm.ffi(command));
    }

    function testOracleGeneratorHonorsRequestedCaseCount() public view {
        uint256[] memory expected = vm.parseJsonUintArray(json, ".unsignedWadMul.expected");
        assertEq(expected.length, oracleCases, "oracle case count");
    }

    function testUnsignedWadOperationsMatchPythonBigIntOracle() public view {
        _assertUnsignedWadMul(".unsignedWadMul");
        _assertUnsignedWadDiv(".unsignedWadDiv");
        _assertUnsignedWadDivUp(".unsignedWadDivUp");
    }

    function testUnsignedRayOperationsMatchPythonBigIntOracle() public view {
        _assertUnsignedRayMul(".unsignedRayMul");
        _assertUnsignedRayDiv(".unsignedRayDiv");
        _assertUnsignedRayDivUp(".unsignedRayDivUp");
    }

    function testUnsignedCrossUnitOperationsMatchPythonBigIntOracle() public view {
        uint256[] memory wad = vm.parseJsonUintArray(json, ".unsignedWadRayMul.wad");
        uint256[] memory ray = vm.parseJsonUintArray(json, ".unsignedWadRayMul.ray");
        uint256[] memory expectedRad = vm.parseJsonUintArray(json, ".unsignedWadRayMul.expected");
        assertEq(wad.length, expectedRad.length, "wad ray vector length");

        for (uint256 i; i < expectedRad.length; ++i) {
            assertEq(Rad.unwrap(Wad.wrap(wad[i]).mul(Ray.wrap(ray[i]))), expectedRad[i], "wad ray oracle");
            assertEq(Rad.unwrap(Ray.wrap(ray[i]).mul(Wad.wrap(wad[i]))), expectedRad[i], "ray wad oracle");
        }

        uint256[] memory rad = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.rad");
        uint256[] memory rayDenominator = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.ray");
        uint256[] memory expectedWad = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.expected");
        assertEq(rad.length, expectedWad.length, "rad ray vector length");

        for (uint256 i; i < expectedWad.length; ++i) {
            assertEq(Wad.unwrap(Rad.wrap(rad[i]).div(Ray.wrap(rayDenominator[i]))), expectedWad[i], "rad ray oracle");
        }

        uint256[] memory radUp = vm.parseJsonUintArray(json, ".unsignedRadRayDivUp.rad");
        uint256[] memory rayDenominatorUp = vm.parseJsonUintArray(json, ".unsignedRadRayDivUp.ray");
        uint256[] memory expectedWadUp = vm.parseJsonUintArray(json, ".unsignedRadRayDivUp.expected");
        assertEq(radUp.length, expectedWadUp.length, "rad ray div up vector length");

        for (uint256 i; i < expectedWadUp.length; ++i) {
            assertEq(
                Wad.unwrap(Rad.wrap(radUp[i]).divUp(Ray.wrap(rayDenominatorUp[i]))),
                expectedWadUp[i],
                "rad ray div up oracle"
            );
        }

        uint256[] memory radForWad = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.rad");
        uint256[] memory wadDenominator = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.wad");
        uint256[] memory expectedRay = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.expected");
        assertEq(radForWad.length, expectedRay.length, "rad wad vector length");

        for (uint256 i; i < expectedRay.length; ++i) {
            assertEq(
                Ray.unwrap(Rad.wrap(radForWad[i]).div(Wad.wrap(wadDenominator[i]))), expectedRay[i], "rad wad oracle"
            );
        }

        uint256[] memory radForWadUp = vm.parseJsonUintArray(json, ".unsignedRadWadDivUp.rad");
        uint256[] memory wadDenominatorUp = vm.parseJsonUintArray(json, ".unsignedRadWadDivUp.wad");
        uint256[] memory expectedRayUp = vm.parseJsonUintArray(json, ".unsignedRadWadDivUp.expected");
        assertEq(radForWadUp.length, expectedRayUp.length, "rad wad div up vector length");

        for (uint256 i; i < expectedRayUp.length; ++i) {
            assertEq(
                Ray.unwrap(Rad.wrap(radForWadUp[i]).divUp(Wad.wrap(wadDenominatorUp[i]))),
                expectedRayUp[i],
                "rad wad div up oracle"
            );
        }
    }

    function testUnsignedAddSubAndCompareMatchPythonBigIntOracle() public view {
        _assertUnsignedSameUnit(".unsignedWadSameUnit", 0);
        _assertUnsignedSameUnit(".unsignedRaySameUnit", 1);
        _assertUnsignedSameUnit(".unsignedRadSameUnit", 2);
    }

    function testUnsignedConversionsMatchPythonBigIntOracle() public {
        _assertUnsignedConversions();
        _assertUnsignedConversionReverts();
    }

    function testUnsignedOperatorNamespaceAndMemberHelpersAgree() public view {
        uint256[] memory x = vm.parseJsonUintArray(json, ".unsignedWadMul.x");
        uint256[] memory y = vm.parseJsonUintArray(json, ".unsignedWadMul.y");
        for (uint256 i; i < x.length; ++i) {
            Wad wx = Wad.wrap(x[i]);
            Wad wy = Wad.wrap(y[i]);
            assertEq(Wad.unwrap(wx * wy), Wad.unwrap(TypedMath.mul(wx, wy)), "wad operator namespace");
            assertEq(Wad.unwrap(wx * wy), Wad.unwrap(wx.mul(wy)), "wad operator member");
        }

        uint256[] memory rayX = vm.parseJsonUintArray(json, ".unsignedRayDiv.x");
        uint256[] memory rayY = vm.parseJsonUintArray(json, ".unsignedRayDiv.y");
        for (uint256 i; i < rayX.length; ++i) {
            Ray rx = Ray.wrap(rayX[i]);
            Ray ry = Ray.wrap(rayY[i]);
            assertEq(Ray.unwrap(rx / ry), Ray.unwrap(TypedMath.div(rx, ry)), "ray operator namespace");
            assertEq(Ray.unwrap(rx / ry), Ray.unwrap(rx.div(ry)), "ray operator member");
        }

        uint256[] memory wad = vm.parseJsonUintArray(json, ".unsignedWadRayMul.wad");
        uint256[] memory ray = vm.parseJsonUintArray(json, ".unsignedWadRayMul.ray");
        for (uint256 i; i < wad.length; ++i) {
            Wad w = Wad.wrap(wad[i]);
            Ray r = Ray.wrap(ray[i]);
            assertEq(Rad.unwrap(TypedMath.mul(w, r)), Rad.unwrap(w.mul(r)), "wad ray member");
            assertEq(Rad.unwrap(TypedMath.mul(r, w)), Rad.unwrap(r.mul(w)), "ray wad member");
        }
    }

    function _assertUnsignedSameUnit(string memory key, uint256 unit) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory addExpected = vm.parseJsonUintArray(json, string.concat(key, ".add"));
        uint256[] memory subExpected = vm.parseJsonUintArray(json, string.concat(key, ".sub"));
        uint256[] memory minExpected = vm.parseJsonUintArray(json, string.concat(key, ".min"));
        uint256[] memory maxExpected = vm.parseJsonUintArray(json, string.concat(key, ".max"));
        assertEq(x.length, addExpected.length, "unsigned same-unit vector length");

        for (uint256 i; i < x.length; ++i) {
            if (unit == 0) {
                Wad a = Wad.wrap(x[i]);
                Wad b = Wad.wrap(y[i]);
                assertEq(Wad.unwrap(a + b), addExpected[i], "wad add oracle");
                assertEq(Wad.unwrap(a - b), subExpected[i], "wad sub oracle");
                assertEq(Wad.unwrap(a.min(b)), minExpected[i], "wad min oracle");
                assertEq(Wad.unwrap(a.max(b)), maxExpected[i], "wad max oracle");
            } else if (unit == 1) {
                Ray a = Ray.wrap(x[i]);
                Ray b = Ray.wrap(y[i]);
                assertEq(Ray.unwrap(a + b), addExpected[i], "ray add oracle");
                assertEq(Ray.unwrap(a - b), subExpected[i], "ray sub oracle");
                assertEq(Ray.unwrap(a.min(b)), minExpected[i], "ray min oracle");
                assertEq(Ray.unwrap(a.max(b)), maxExpected[i], "ray max oracle");
            } else {
                Rad a = Rad.wrap(x[i]);
                Rad b = Rad.wrap(y[i]);
                assertEq(Rad.unwrap(a + b), addExpected[i], "rad add oracle");
                assertEq(Rad.unwrap(a - b), subExpected[i], "rad sub oracle");
                assertEq(Rad.unwrap(a.min(b)), minExpected[i], "rad min oracle");
                assertEq(Rad.unwrap(a.max(b)), maxExpected[i], "rad max oracle");
            }
        }

        _assertUnsignedComparisons(key, unit, x, y);
    }

    function _assertUnsignedComparisons(string memory key, uint256 unit, uint256[] memory x, uint256[] memory y)
        internal
        view
    {
        bool[] memory ltExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lt"));
        bool[] memory lteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lte"));
        bool[] memory gtExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gt"));
        bool[] memory gteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gte"));
        bool[] memory eqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".eq"));
        bool[] memory neqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".neq"));

        for (uint256 i; i < x.length; ++i) {
            if (unit == 0) {
                Wad a = Wad.wrap(x[i]);
                Wad b = Wad.wrap(y[i]);
                assertEq(a < b, ltExpected[i], "wad lt oracle");
                assertEq(a <= b, lteExpected[i], "wad lte oracle");
                assertEq(a > b, gtExpected[i], "wad gt oracle");
                assertEq(a >= b, gteExpected[i], "wad gte oracle");
                assertEq(a == b, eqExpected[i], "wad eq oracle");
                assertEq(a != b, neqExpected[i], "wad neq oracle");
            } else if (unit == 1) {
                Ray a = Ray.wrap(x[i]);
                Ray b = Ray.wrap(y[i]);
                assertEq(a < b, ltExpected[i], "ray lt oracle");
                assertEq(a <= b, lteExpected[i], "ray lte oracle");
                assertEq(a > b, gtExpected[i], "ray gt oracle");
                assertEq(a >= b, gteExpected[i], "ray gte oracle");
                assertEq(a == b, eqExpected[i], "ray eq oracle");
                assertEq(a != b, neqExpected[i], "ray neq oracle");
            } else {
                Rad a = Rad.wrap(x[i]);
                Rad b = Rad.wrap(y[i]);
                assertEq(a < b, ltExpected[i], "rad lt oracle");
                assertEq(a <= b, lteExpected[i], "rad lte oracle");
                assertEq(a > b, gtExpected[i], "rad gt oracle");
                assertEq(a >= b, gteExpected[i], "rad gte oracle");
                assertEq(a == b, eqExpected[i], "rad eq oracle");
                assertEq(a != b, neqExpected[i], "rad neq oracle");
            }
        }
    }

    function _assertUnsignedConversions() internal view {
        uint256[] memory wad = vm.parseJsonUintArray(json, ".unsignedConversions.wad");
        uint256[] memory ray = vm.parseJsonUintArray(json, ".unsignedConversions.ray");
        uint256[] memory rad = vm.parseJsonUintArray(json, ".unsignedConversions.rad");
        uint256[] memory lossyRay = vm.parseJsonUintArray(json, ".unsignedConversions.lossyRay");
        uint256[] memory lossyRad = vm.parseJsonUintArray(json, ".unsignedConversions.lossyRad");

        for (uint256 i; i < wad.length; ++i) {
            assertEq(Ray.unwrap(TypedMath.toRay(Wad.wrap(wad[i]))), ray[i], "wad to ray oracle");
            assertEq(Rad.unwrap(TypedMath.toRad(Wad.wrap(wad[i]))), rad[i], "wad to rad oracle");
            assertEq(Wad.unwrap(TypedMath.toWad(Ray.wrap(ray[i]))), wad[i], "ray to wad oracle");
            assertEq(Ray.unwrap(TypedMath.toRay(Rad.wrap(rad[i]))), ray[i], "rad to ray oracle");
            assertEq(Wad.unwrap(TypedMath.toWad(Rad.wrap(rad[i]))), wad[i], "rad to wad oracle");
            assertEq(Wad.unwrap(TypedMath.truncWad(Ray.wrap(lossyRay[i]))), lossyRay[i] / 1e9, "trunc ray wad oracle");
            assertEq(Ray.unwrap(TypedMath.truncRay(Rad.wrap(lossyRad[i]))), lossyRad[i] / 1e18, "trunc rad ray oracle");
            assertEq(Wad.unwrap(TypedMath.truncWad(Rad.wrap(lossyRad[i]))), lossyRad[i] / 1e27, "trunc rad wad oracle");
        }
    }

    function _assertUnsignedConversionReverts() internal {
        uint256[] memory lossyRay = vm.parseJsonUintArray(json, ".unsignedConversions.lossyRay");
        uint256[] memory lossyRad = vm.parseJsonUintArray(json, ".unsignedConversions.lossyRad");

        for (uint256 i; i < lossyRay.length; ++i) {
            vm.expectRevert(PrecisionLoss.selector);
            this.toWadFromRay(lossyRay[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toRayFromRad(lossyRad[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toWadFromRad(lossyRad[i]);
        }
    }

    function _assertUnsignedWadMul(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned wad mul vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Wad.unwrap(Wad.wrap(x[i]) * Wad.wrap(y[i])), expected[i], "unsigned wad mul oracle");
        }
    }

    function _assertUnsignedWadDiv(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned wad div vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Wad.unwrap(Wad.wrap(x[i]) / Wad.wrap(y[i])), expected[i], "unsigned wad div oracle");
        }
    }

    function _assertUnsignedWadDivUp(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned wad div up vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Wad.unwrap(Wad.wrap(x[i]).divUp(Wad.wrap(y[i]))), expected[i], "unsigned wad div up oracle");
        }
    }

    function _assertUnsignedRayMul(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned ray mul vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Ray.unwrap(Ray.wrap(x[i]) * Ray.wrap(y[i])), expected[i], "unsigned ray mul oracle");
        }
    }

    function _assertUnsignedRayDiv(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned ray div vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Ray.unwrap(Ray.wrap(x[i]) / Ray.wrap(y[i])), expected[i], "unsigned ray div oracle");
        }
    }

    function _assertUnsignedRayDivUp(string memory key) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory expected = vm.parseJsonUintArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "unsigned ray div up vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(Ray.unwrap(Ray.wrap(x[i]).divUp(Ray.wrap(y[i]))), expected[i], "unsigned ray div up oracle");
        }
    }

    function toWadFromRay(uint256 x) external pure returns (Wad) {
        return TypedMath.toWad(Ray.wrap(x));
    }

    function toRayFromRad(uint256 x) external pure returns (Ray) {
        return TypedMath.toRay(Rad.wrap(x));
    }

    function toWadFromRad(uint256 x) external pure returns (Wad) {
        return TypedMath.toWad(Rad.wrap(x));
    }
}
