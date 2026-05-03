// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {Rad, Ray, SignedRay, SignedWad, Wad} from "../src/TypedMath.sol";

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
        }

        uint256[] memory rad = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.rad");
        uint256[] memory rayDenominator = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.ray");
        uint256[] memory expectedWad = vm.parseJsonUintArray(json, ".unsignedRadRayDiv.expected");
        assertEq(rad.length, expectedWad.length, "rad ray vector length");

        for (uint256 i; i < expectedWad.length; ++i) {
            assertEq(Wad.unwrap(Rad.wrap(rad[i]).div(Ray.wrap(rayDenominator[i]))), expectedWad[i], "rad ray oracle");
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
}
