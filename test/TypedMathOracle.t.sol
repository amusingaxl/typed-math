// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {
    NegativeToUnsigned,
    PrecisionLoss,
    Rad,
    Ray,
    SignedRad,
    SignedRay,
    SignedWad,
    TypedMath,
    UnsignedToSignedOverflow,
    Wad
} from "../src/TypedMath.sol";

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
    }

    function testUnsignedRayOperationsMatchPythonBigIntOracle() public view {
        _assertUnsignedRayMul(".unsignedRayMul");
        _assertUnsignedRayDiv(".unsignedRayDiv");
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

        uint256[] memory radForWad = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.rad");
        uint256[] memory wadDenominator = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.wad");
        uint256[] memory expectedRay = vm.parseJsonUintArray(json, ".unsignedRadWadDiv.expected");
        assertEq(radForWad.length, expectedRay.length, "rad wad vector length");

        for (uint256 i; i < expectedRay.length; ++i) {
            assertEq(
                Ray.unwrap(Rad.wrap(radForWad[i]).div(Wad.wrap(wadDenominator[i]))), expectedRay[i], "rad wad oracle"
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

    function testSignedWadOperationsMatchPythonBigIntOracle() public view {
        _assertSignedWadMul(".signedWadMul");
        _assertSignedWadDiv(".signedWadDiv");
    }

    function testSignedRayOperationsMatchPythonBigIntOracle() public view {
        _assertSignedRayMul(".signedRayMul");
        _assertSignedRayDiv(".signedRayDiv");
    }

    function testSignedAddSubAndCompareMatchPythonBigIntOracle() public view {
        _assertSignedSameUnit(".signedWadSameUnit", 0);
        _assertSignedSameUnit(".signedRaySameUnit", 1);
        _assertSignedSameUnit(".signedRadSameUnit", 2);
    }

    function testSignedCrossUnitOperationsMatchPythonBigIntOracle() public view {
        int256[] memory wad = vm.parseJsonIntArray(json, ".signedWadRayMul.wad");
        int256[] memory ray = vm.parseJsonIntArray(json, ".signedWadRayMul.ray");
        int256[] memory expectedRad = vm.parseJsonIntArray(json, ".signedWadRayMul.expected");
        assertEq(wad.length, expectedRad.length, "signed wad ray vector length");

        for (uint256 i; i < expectedRad.length; ++i) {
            assertEq(
                SignedRad.unwrap(SignedWad.wrap(wad[i]).mul(SignedRay.wrap(ray[i]))),
                expectedRad[i],
                "signed wad ray oracle"
            );
            assertEq(
                SignedRad.unwrap(SignedRay.wrap(ray[i]).mul(SignedWad.wrap(wad[i]))),
                expectedRad[i],
                "signed ray wad oracle"
            );
        }

        int256[] memory rad = vm.parseJsonIntArray(json, ".signedRadRayDiv.rad");
        int256[] memory rayDenominator = vm.parseJsonIntArray(json, ".signedRadRayDiv.ray");
        int256[] memory expectedWad = vm.parseJsonIntArray(json, ".signedRadRayDiv.expected");
        assertEq(rad.length, expectedWad.length, "signed rad ray vector length");

        for (uint256 i; i < expectedWad.length; ++i) {
            assertEq(
                SignedWad.unwrap(SignedRad.wrap(rad[i]).div(SignedRay.wrap(rayDenominator[i]))),
                expectedWad[i],
                "signed rad ray oracle"
            );
        }

        int256[] memory radForWad = vm.parseJsonIntArray(json, ".signedRadWadDiv.rad");
        int256[] memory wadDenominator = vm.parseJsonIntArray(json, ".signedRadWadDiv.wad");
        int256[] memory expectedRay = vm.parseJsonIntArray(json, ".signedRadWadDiv.expected");
        assertEq(radForWad.length, expectedRay.length, "signed rad wad vector length");

        for (uint256 i; i < expectedRay.length; ++i) {
            assertEq(
                SignedRay.unwrap(SignedRad.wrap(radForWad[i]).div(SignedWad.wrap(wadDenominator[i]))),
                expectedRay[i],
                "signed rad wad oracle"
            );
        }
    }

    function testSignedConversionsMatchPythonBigIntOracle() public {
        _assertSignedConversions();
        _assertSignedConversionReverts();
    }

    function _assertUnsignedSameUnit(string memory key, uint256 unit) internal view {
        uint256[] memory x = vm.parseJsonUintArray(json, string.concat(key, ".x"));
        uint256[] memory y = vm.parseJsonUintArray(json, string.concat(key, ".y"));
        uint256[] memory addExpected = vm.parseJsonUintArray(json, string.concat(key, ".add"));
        uint256[] memory subExpected = vm.parseJsonUintArray(json, string.concat(key, ".sub"));
        bool[] memory ltExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lt"));
        bool[] memory lteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lte"));
        bool[] memory gtExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gt"));
        bool[] memory gteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gte"));
        bool[] memory eqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".eq"));
        bool[] memory neqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".neq"));
        assertEq(x.length, addExpected.length, "unsigned same-unit vector length");

        for (uint256 i; i < x.length; ++i) {
            if (unit == 0) {
                Wad a = Wad.wrap(x[i]);
                Wad b = Wad.wrap(y[i]);
                assertEq(Wad.unwrap(a + b), addExpected[i], "wad add oracle");
                assertEq(Wad.unwrap(a - b), subExpected[i], "wad sub oracle");
                assertEq(a < b, ltExpected[i], "wad lt oracle");
                assertEq(a <= b, lteExpected[i], "wad lte oracle");
                assertEq(a > b, gtExpected[i], "wad gt oracle");
                assertEq(a >= b, gteExpected[i], "wad gte oracle");
                assertEq(a == b, eqExpected[i], "wad eq oracle");
                assertEq(a != b, neqExpected[i], "wad neq oracle");
            } else if (unit == 1) {
                Ray a = Ray.wrap(x[i]);
                Ray b = Ray.wrap(y[i]);
                assertEq(Ray.unwrap(a + b), addExpected[i], "ray add oracle");
                assertEq(Ray.unwrap(a - b), subExpected[i], "ray sub oracle");
                assertEq(a < b, ltExpected[i], "ray lt oracle");
                assertEq(a <= b, lteExpected[i], "ray lte oracle");
                assertEq(a > b, gtExpected[i], "ray gt oracle");
                assertEq(a >= b, gteExpected[i], "ray gte oracle");
                assertEq(a == b, eqExpected[i], "ray eq oracle");
                assertEq(a != b, neqExpected[i], "ray neq oracle");
            } else {
                Rad a = Rad.wrap(x[i]);
                Rad b = Rad.wrap(y[i]);
                assertEq(Rad.unwrap(a + b), addExpected[i], "rad add oracle");
                assertEq(Rad.unwrap(a - b), subExpected[i], "rad sub oracle");
                assertEq(a < b, ltExpected[i], "rad lt oracle");
                assertEq(a <= b, lteExpected[i], "rad lte oracle");
                assertEq(a > b, gtExpected[i], "rad gt oracle");
                assertEq(a >= b, gteExpected[i], "rad gte oracle");
                assertEq(a == b, eqExpected[i], "rad eq oracle");
                assertEq(a != b, neqExpected[i], "rad neq oracle");
            }
        }
    }

    function _assertSignedSameUnit(string memory key, uint256 unit) internal view {
        int256[] memory x = vm.parseJsonIntArray(json, string.concat(key, ".x"));
        int256[] memory y = vm.parseJsonIntArray(json, string.concat(key, ".y"));
        int256[] memory addExpected = vm.parseJsonIntArray(json, string.concat(key, ".add"));
        int256[] memory subExpected = vm.parseJsonIntArray(json, string.concat(key, ".sub"));
        bool[] memory ltExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lt"));
        bool[] memory lteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".lte"));
        bool[] memory gtExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gt"));
        bool[] memory gteExpected = vm.parseJsonBoolArray(json, string.concat(key, ".gte"));
        bool[] memory eqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".eq"));
        bool[] memory neqExpected = vm.parseJsonBoolArray(json, string.concat(key, ".neq"));
        assertEq(x.length, addExpected.length, "signed same-unit vector length");

        for (uint256 i; i < x.length; ++i) {
            if (unit == 0) {
                SignedWad a = SignedWad.wrap(x[i]);
                SignedWad b = SignedWad.wrap(y[i]);
                assertEq(SignedWad.unwrap(a + b), addExpected[i], "signed wad add oracle");
                assertEq(SignedWad.unwrap(a - b), subExpected[i], "signed wad sub oracle");
                assertEq(a < b, ltExpected[i], "signed wad lt oracle");
                assertEq(a <= b, lteExpected[i], "signed wad lte oracle");
                assertEq(a > b, gtExpected[i], "signed wad gt oracle");
                assertEq(a >= b, gteExpected[i], "signed wad gte oracle");
                assertEq(a == b, eqExpected[i], "signed wad eq oracle");
                assertEq(a != b, neqExpected[i], "signed wad neq oracle");
            } else if (unit == 1) {
                SignedRay a = SignedRay.wrap(x[i]);
                SignedRay b = SignedRay.wrap(y[i]);
                assertEq(SignedRay.unwrap(a + b), addExpected[i], "signed ray add oracle");
                assertEq(SignedRay.unwrap(a - b), subExpected[i], "signed ray sub oracle");
                assertEq(a < b, ltExpected[i], "signed ray lt oracle");
                assertEq(a <= b, lteExpected[i], "signed ray lte oracle");
                assertEq(a > b, gtExpected[i], "signed ray gt oracle");
                assertEq(a >= b, gteExpected[i], "signed ray gte oracle");
                assertEq(a == b, eqExpected[i], "signed ray eq oracle");
                assertEq(a != b, neqExpected[i], "signed ray neq oracle");
            } else {
                SignedRad a = SignedRad.wrap(x[i]);
                SignedRad b = SignedRad.wrap(y[i]);
                assertEq(SignedRad.unwrap(a + b), addExpected[i], "signed rad add oracle");
                assertEq(SignedRad.unwrap(a - b), subExpected[i], "signed rad sub oracle");
                assertEq(a < b, ltExpected[i], "signed rad lt oracle");
                assertEq(a <= b, lteExpected[i], "signed rad lte oracle");
                assertEq(a > b, gtExpected[i], "signed rad gt oracle");
                assertEq(a >= b, gteExpected[i], "signed rad gte oracle");
                assertEq(a == b, eqExpected[i], "signed rad eq oracle");
                assertEq(a != b, neqExpected[i], "signed rad neq oracle");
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
        uint256[] memory tooLarge = vm.parseJsonUintArray(json, ".unsignedConversions.tooLargeSigned");

        for (uint256 i; i < lossyRay.length; ++i) {
            vm.expectRevert(PrecisionLoss.selector);
            this.toWadFromRay(lossyRay[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toRayFromRad(lossyRad[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toWadFromRad(lossyRad[i]);

            vm.expectRevert(UnsignedToSignedOverflow.selector);
            this.toSignedWadFromRaw(tooLarge[i]);
        }
    }

    function _assertSignedConversions() internal view {
        int256[] memory wad = vm.parseJsonIntArray(json, ".signedConversions.wad");
        int256[] memory ray = vm.parseJsonIntArray(json, ".signedConversions.ray");
        int256[] memory rad = vm.parseJsonIntArray(json, ".signedConversions.rad");
        int256[] memory lossyRay = vm.parseJsonIntArray(json, ".signedConversions.lossyRay");
        int256[] memory lossyRad = vm.parseJsonIntArray(json, ".signedConversions.lossyRad");

        for (uint256 i; i < wad.length; ++i) {
            assertEq(SignedRay.unwrap(TypedMath.toSignedRay(SignedWad.wrap(wad[i]))), ray[i], "signed wad ray oracle");
            assertEq(SignedRad.unwrap(TypedMath.toSignedRad(SignedWad.wrap(wad[i]))), rad[i], "signed wad rad oracle");
            assertEq(SignedWad.unwrap(TypedMath.toSignedWad(SignedRay.wrap(ray[i]))), wad[i], "signed ray wad oracle");
            assertEq(SignedRay.unwrap(TypedMath.toSignedRay(SignedRad.wrap(rad[i]))), ray[i], "signed rad ray oracle");
            assertEq(SignedWad.unwrap(TypedMath.toSignedWad(SignedRad.wrap(rad[i]))), wad[i], "signed rad wad oracle");
            assertEq(
                SignedWad.unwrap(TypedMath.truncSignedWad(SignedRay.wrap(lossyRay[i]))),
                lossyRay[i] / int256(1e9),
                "trunc signed ray wad oracle"
            );
            assertEq(
                SignedRay.unwrap(TypedMath.truncSignedRay(SignedRad.wrap(lossyRad[i]))),
                lossyRad[i] / int256(1e18),
                "trunc signed rad ray oracle"
            );
            assertEq(
                SignedWad.unwrap(TypedMath.truncSignedWad(SignedRad.wrap(lossyRad[i]))),
                lossyRad[i] / int256(1e27),
                "trunc signed rad wad oracle"
            );
        }
    }

    function _assertSignedConversionReverts() internal {
        int256[] memory lossyRay = vm.parseJsonIntArray(json, ".signedConversions.lossyRay");
        int256[] memory lossyRad = vm.parseJsonIntArray(json, ".signedConversions.lossyRad");
        int256[] memory negative = vm.parseJsonIntArray(json, ".signedConversions.negative");

        for (uint256 i; i < lossyRay.length; ++i) {
            vm.expectRevert(PrecisionLoss.selector);
            this.toSignedWadFromSignedRay(lossyRay[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toSignedRayFromSignedRad(lossyRad[i]);

            vm.expectRevert(PrecisionLoss.selector);
            this.toSignedWadFromSignedRad(lossyRad[i]);

            vm.expectRevert(NegativeToUnsigned.selector);
            this.toUnsignedWadFromRaw(negative[i]);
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

    function _assertSignedWadMul(string memory key) internal view {
        int256[] memory x = vm.parseJsonIntArray(json, string.concat(key, ".x"));
        int256[] memory y = vm.parseJsonIntArray(json, string.concat(key, ".y"));
        int256[] memory expected = vm.parseJsonIntArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "signed wad mul vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(
                SignedWad.unwrap(SignedWad.wrap(x[i]) * SignedWad.wrap(y[i])), expected[i], "signed wad mul oracle"
            );
        }
    }

    function _assertSignedWadDiv(string memory key) internal view {
        int256[] memory x = vm.parseJsonIntArray(json, string.concat(key, ".x"));
        int256[] memory y = vm.parseJsonIntArray(json, string.concat(key, ".y"));
        int256[] memory expected = vm.parseJsonIntArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "signed wad div vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(
                SignedWad.unwrap(SignedWad.wrap(x[i]) / SignedWad.wrap(y[i])), expected[i], "signed wad div oracle"
            );
        }
    }

    function _assertSignedRayMul(string memory key) internal view {
        int256[] memory x = vm.parseJsonIntArray(json, string.concat(key, ".x"));
        int256[] memory y = vm.parseJsonIntArray(json, string.concat(key, ".y"));
        int256[] memory expected = vm.parseJsonIntArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "signed ray mul vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(
                SignedRay.unwrap(SignedRay.wrap(x[i]) * SignedRay.wrap(y[i])), expected[i], "signed ray mul oracle"
            );
        }
    }

    function _assertSignedRayDiv(string memory key) internal view {
        int256[] memory x = vm.parseJsonIntArray(json, string.concat(key, ".x"));
        int256[] memory y = vm.parseJsonIntArray(json, string.concat(key, ".y"));
        int256[] memory expected = vm.parseJsonIntArray(json, string.concat(key, ".expected"));
        assertEq(x.length, expected.length, "signed ray div vector length");

        for (uint256 i; i < expected.length; ++i) {
            assertEq(
                SignedRay.unwrap(SignedRay.wrap(x[i]) / SignedRay.wrap(y[i])), expected[i], "signed ray div oracle"
            );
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

    function toSignedWadFromRaw(uint256 x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(Wad.wrap(x));
    }

    function toSignedWadFromSignedRay(int256 x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(SignedRay.wrap(x));
    }

    function toSignedRayFromSignedRad(int256 x) external pure returns (SignedRay) {
        return TypedMath.toSignedRay(SignedRad.wrap(x));
    }

    function toSignedWadFromSignedRad(int256 x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(SignedRad.wrap(x));
    }

    function toUnsignedWadFromRaw(int256 x) external pure returns (Wad) {
        return TypedMath.toWad(SignedWad.wrap(x));
    }
}
