// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {Rad, Ray, TypedMath, Wad, WadFactor} from "../src/TypedMath.sol";

contract TypedMathUnsignedTest is Test {
    function testWadFactorOperatorMulReturnsWadFactor() public pure {
        WadFactor one = WadFactor.wrap(1e18);
        WadFactor half = WadFactor.wrap(0.5e18);

        WadFactor result = one * half;

        assertEq(WadFactor.unwrap(result), 0.5e18, "wad factor mul result");
    }

    function testWadFactorOperatorMulRoundsDown() public pure {
        WadFactor oneWei = WadFactor.wrap(1);
        WadFactor half = WadFactor.wrap(0.5e18);

        WadFactor result = oneWei * half;

        assertEq(WadFactor.unwrap(result), 0, "wad factor operator mul down");
        assertEq(WadFactor.unwrap(oneWei.wmul(half)), 1, "wad factor named wmul half-up");
        assertEq(WadFactor.unwrap(oneWei.wmulDown(half)), 0, "wad factor named wmul down");
    }

    function testWadFactorScalingCanRoundDown() public pure {
        Wad oneWei = Wad.wrap(1);
        WadFactor half = WadFactor.wrap(0.5e18);

        assertEq(Wad.unwrap(oneWei.wmul(half)), 1, "wad factor named wmul half-up");
        assertEq(Wad.unwrap(half.wmul(oneWei)), 1, "factor wad named wmul half-up");
        assertEq(Wad.unwrap(oneWei.wmulDown(half)), 0, "wad factor named wmul down");
        assertEq(Wad.unwrap(half.wmulDown(oneWei)), 0, "factor wad named wmul down");
        assertEq(Wad.unwrap(TypedMath.wmulDown(oneWei, half)), 0, "typed wad factor wmul down");
        assertEq(Wad.unwrap(TypedMath.wmulDown(half, oneWei)), 0, "typed factor wad wmul down");
    }

    function testWadDivWadReturnsWadFactorWithMakerRounding() public pure {
        Wad oneWei = Wad.wrap(1);
        Wad two = Wad.wrap(2e18);

        WadFactor result = TypedMath.wdiv(oneWei, two);

        assertEq(WadFactor.unwrap(result), 1, "wad div half-up");
    }

    function testRayOperatorMulRoundsDown() public pure {
        Ray oneWei = Ray.wrap(1);
        Ray half = Ray.wrap(0.5e27);

        Ray result = oneWei * half;

        assertEq(Ray.unwrap(result), 0, "ray operator mul down");
        assertEq(Ray.unwrap(oneWei.rmul(half)), 1, "ray named rmul half-up");
        assertEq(Ray.unwrap(oneWei.rmulDown(half)), 0, "ray named rmul down");
    }

    function testRayOperatorDivRoundsDown() public pure {
        Ray oneWei = Ray.wrap(1);
        Ray two = Ray.wrap(2e27);

        Ray result = oneWei / two;

        assertEq(Ray.unwrap(result), 0, "ray operator div down");
        assertEq(Ray.unwrap(oneWei.rdiv(two)), 1, "ray named rdiv half-up");
        assertEq(Ray.unwrap(oneWei.rdivDown(two)), 0, "ray named rdiv down");
    }

    function testWadFactorOperatorDivRoundsDown() public pure {
        WadFactor oneWei = WadFactor.wrap(1);
        WadFactor two = WadFactor.wrap(2e18);

        WadFactor result = oneWei / two;

        assertEq(WadFactor.unwrap(result), 0, "wad factor operator div down");
        assertEq(WadFactor.unwrap(oneWei.wdiv(two)), 1, "wad factor named wdiv half-up");
        assertEq(WadFactor.unwrap(oneWei.wdivDown(two)), 0, "wad factor named wdiv down");
    }

    function testWdivDownAndModReconstructScaledNumerator() public pure {
        Wad x = Wad.wrap(5);
        Wad y = Wad.wrap(2e18);

        WadFactor q = x.wdivDown(y);
        uint256 r = x.wdivDownMod(y);
        uint256 n = Wad.unwrap(x) * 1e18;

        assertEq(WadFactor.unwrap(q), n / Wad.unwrap(y), "wad quotient");
        assertEq(r, n % Wad.unwrap(y), "wad remainder");
        assertEq(n, Wad.unwrap(y) * WadFactor.unwrap(q) + r, "wad reconstruction");
        assertLt(r, Wad.unwrap(y), "wad remainder bound");
    }

    function testWadFactorWdivDownModReconstructsScaledNumerator() public pure {
        WadFactor x = WadFactor.wrap(5);
        WadFactor y = WadFactor.wrap(2e18);

        WadFactor q = x.wdivDown(y);
        uint256 r = x.wdivDownMod(y);
        uint256 n = WadFactor.unwrap(x) * 1e18;

        assertEq(WadFactor.unwrap(q), n / WadFactor.unwrap(y), "factor quotient");
        assertEq(r, n % WadFactor.unwrap(y), "factor remainder");
        assertEq(n, WadFactor.unwrap(y) * WadFactor.unwrap(q) + r, "factor reconstruction");
        assertLt(r, WadFactor.unwrap(y), "factor remainder bound");
    }

    function testRdivDownModReconstructsScaledNumerator() public pure {
        Ray x = Ray.wrap(5);
        Ray y = Ray.wrap(2e27);

        Ray q = x.rdivDown(y);
        uint256 r = x.rdivDownMod(y);
        uint256 n = Ray.unwrap(x) * 1e27;

        assertEq(Ray.unwrap(q), n / Ray.unwrap(y), "ray quotient");
        assertEq(r, n % Ray.unwrap(y), "ray remainder");
        assertEq(n, Ray.unwrap(y) * Ray.unwrap(q) + r, "ray reconstruction");
        assertLt(r, Ray.unwrap(y), "ray remainder bound");
    }

    function testWdivDownModDoesNotPairWithHalfUpWdivAtRoundingBoundary() public pure {
        Wad x = Wad.wrap(1);
        Wad y = Wad.wrap(2e18);
        uint256 n = Wad.unwrap(x) * 1e18;

        WadFactor qHalfUp = x.wdiv(y);
        uint256 rDown = x.wdivDownMod(y);

        assertNotEq(n, Wad.unwrap(y) * WadFactor.unwrap(qHalfUp) + rDown, "half-up wad reconstruction");
    }

    function testRdivDownModDoesNotPairWithHalfUpRdivAtRoundingBoundary() public pure {
        Ray x = Ray.wrap(1);
        Ray y = Ray.wrap(2e27);
        uint256 n = Ray.unwrap(x) * 1e27;

        Ray qHalfUp = x.rdiv(y);
        uint256 rDown = x.rdivDownMod(y);

        assertNotEq(n, Ray.unwrap(y) * Ray.unwrap(qHalfUp) + rDown, "half-up ray reconstruction");
    }

    function testWadMulRayReturnsRadByRawMultiplication() public pure {
        Wad twoWad = Wad.wrap(2e18);
        Ray threeRay = Ray.wrap(3e27);

        Rad result = TypedMath.mul(twoWad, threeRay);

        assertEq(Rad.unwrap(result), 6e45, "wad ray rad");
    }

    function testWadMulRayCanUseMethodStyle() public pure {
        Wad twoWad = Wad.wrap(2e18);
        Ray threeRay = Ray.wrap(3e27);

        Rad result = twoWad.mul(threeRay);

        assertEq(Rad.unwrap(result), 6e45, "wad ray method rad");
    }

    function testRayMulWadReturnsRadByRawMultiplication() public pure {
        Ray threeRay = Ray.wrap(3e27);
        Wad twoWad = Wad.wrap(2e18);

        Rad result = TypedMath.mul(threeRay, twoWad);

        assertEq(Rad.unwrap(result), 6e45, "ray wad rad");
    }

    function testRayMulWadCanUseMethodStyle() public pure {
        Ray threeRay = Ray.wrap(3e27);
        Wad twoWad = Wad.wrap(2e18);

        Rad result = threeRay.mul(twoWad);

        assertEq(Rad.unwrap(result), 6e45, "ray wad method rad");
    }

    function testRadDivRayReturnsWadByRawDivision() public pure {
        Rad sixRad = Rad.wrap(6e45);
        Ray threeRay = Ray.wrap(3e27);

        Wad result = TypedMath.div(sixRad, threeRay);

        assertEq(Wad.unwrap(result), 2e18, "rad ray wad");
    }

    function testRadDivRayCanUseMethodStyle() public pure {
        Rad sixRad = Rad.wrap(6e45);
        Ray threeRay = Ray.wrap(3e27);

        Wad result = sixRad.div(threeRay);

        assertEq(Wad.unwrap(result), 2e18, "rad ray method wad");
    }

    function testRadDivWadReturnsRayByRawDivision() public pure {
        Rad sixRad = Rad.wrap(6e45);
        Wad twoWad = Wad.wrap(2e18);

        Ray result = TypedMath.div(sixRad, twoWad);

        assertEq(Ray.unwrap(result), 3e27, "rad wad ray");
    }

    function testRadDivWadCanUseMethodStyle() public pure {
        Rad sixRad = Rad.wrap(6e45);
        Wad twoWad = Wad.wrap(2e18);

        Ray result = sixRad.div(twoWad);

        assertEq(Ray.unwrap(result), 3e27, "rad wad method ray");
    }

    function testUnsignedDivUpRoundsTowardPositiveInfinity() public pure {
        Wad oneWadWei = Wad.wrap(1);
        Wad threeWad = Wad.wrap(3e18);
        Ray oneRayWei = Ray.wrap(1);
        Ray threeRay = Ray.wrap(3e27);
        Rad fiveRadWei = Rad.wrap(5);
        Ray twoRayWei = Ray.wrap(2);
        Wad twoWadWei = Wad.wrap(2);

        assertEq(WadFactor.unwrap(TypedMath.wdivUp(oneWadWei, threeWad)), 1, "typed wad div up");
        assertEq(WadFactor.unwrap(oneWadWei.wdivUp(threeWad)), 1, "member wad div up");
        assertEq(Ray.unwrap(TypedMath.rdivUp(oneRayWei, threeRay)), 1, "typed ray div up");
        assertEq(Ray.unwrap(oneRayWei.rdivUp(threeRay)), 1, "member ray div up");
        assertEq(Wad.unwrap(TypedMath.divUp(fiveRadWei, twoRayWei)), 3, "typed rad ray div up");
        assertEq(Wad.unwrap(fiveRadWei.divUp(twoRayWei)), 3, "member rad ray div up");
        assertEq(Ray.unwrap(TypedMath.divUp(fiveRadWei, twoWadWei)), 3, "typed rad wad div up");
        assertEq(Ray.unwrap(fiveRadWei.divUp(twoWadWei)), 3, "member rad wad div up");
    }

    function testSameUnitAddSubAndCompare() public pure {
        Wad one = Wad.wrap(1e18);
        Wad two = Wad.wrap(2e18);

        assertEq(Wad.unwrap(one + two), 3e18, "wad add");
        assertEq(Wad.unwrap(two - one), 1e18, "wad sub");
        assertTrue(one < two, "wad lt");
        assertTrue(two > one, "wad gt");
        assertTrue(one <= one, "wad lte");
        assertTrue(two >= two, "wad gte");
        assertTrue(one == Wad.wrap(1e18), "wad eq");
        assertTrue(one != two, "wad neq");
    }

    function testTypedMathExposesUnsignedSameUnitFunctions() public pure {
        Wad oneWad = Wad.wrap(1e18);
        Wad twoWad = Wad.wrap(2e18);
        WadFactor oneFactor = WadFactor.wrap(1e18);
        WadFactor twoFactor = WadFactor.wrap(2e18);
        Ray oneRay = Ray.wrap(1e27);
        Ray twoRay = Ray.wrap(2e27);
        Rad oneRad = Rad.wrap(1e45);
        Rad twoRad = Rad.wrap(2e45);

        assertEq(Wad.unwrap(TypedMath.add(oneWad, twoWad)), 3e18, "typed wad add");
        assertEq(Wad.unwrap(TypedMath.sub(twoWad, oneWad)), 1e18, "typed wad sub");
        assertEq(Wad.unwrap(TypedMath.wmul(oneWad, twoFactor)), 2e18, "typed wad factor mul");
        assertEq(Wad.unwrap(TypedMath.wmulDown(oneWad, twoFactor)), 2e18, "typed wad factor mul down");
        assertEq(Wad.unwrap(TypedMath.wmul(twoFactor, oneWad)), 2e18, "typed factor wad mul");
        assertEq(Wad.unwrap(TypedMath.wmulDown(twoFactor, oneWad)), 2e18, "typed factor wad mul down");
        assertEq(WadFactor.unwrap(TypedMath.wdiv(oneWad, twoWad)), 0.5e18, "typed wad ratio");
        assertEq(Wad.unwrap(TypedMath.min(oneWad, twoWad)), 1e18, "typed wad min");
        assertEq(Wad.unwrap(TypedMath.max(oneWad, twoWad)), 2e18, "typed wad max");
        assertEq(WadFactor.unwrap(TypedMath.add(oneFactor, twoFactor)), 3e18, "typed factor add");
        assertEq(WadFactor.unwrap(TypedMath.sub(twoFactor, oneFactor)), 1e18, "typed factor sub");
        assertEq(WadFactor.unwrap(TypedMath.wmul(oneFactor, twoFactor)), 2e18, "typed factor wmul");
        assertEq(WadFactor.unwrap(TypedMath.wmulDown(oneFactor, twoFactor)), 2e18, "typed factor wmul down");
        assertEq(WadFactor.unwrap(TypedMath.wdiv(oneFactor, twoFactor)), 0.5e18, "typed factor wdiv");
        assertEq(WadFactor.unwrap(TypedMath.wdivDown(oneFactor, twoFactor)), 0.5e18, "typed factor wdiv down");

        assertEq(Ray.unwrap(TypedMath.add(oneRay, twoRay)), 3e27, "typed ray add");
        assertEq(Ray.unwrap(TypedMath.sub(twoRay, oneRay)), 1e27, "typed ray sub");
        assertEq(Ray.unwrap(TypedMath.rmul(oneRay, twoRay)), 2e27, "typed ray rmul");
        assertEq(Ray.unwrap(TypedMath.rmulDown(oneRay, twoRay)), 2e27, "typed ray rmul down");
        assertEq(Ray.unwrap(TypedMath.rdiv(oneRay, twoRay)), 0.5e27, "typed ray rdiv");
        assertEq(Ray.unwrap(TypedMath.rdivDown(oneRay, twoRay)), 0.5e27, "typed ray rdiv down");
        assertEq(Ray.unwrap(TypedMath.min(oneRay, twoRay)), 1e27, "typed ray min");
        assertEq(Ray.unwrap(TypedMath.max(oneRay, twoRay)), 2e27, "typed ray max");

        assertEq(Rad.unwrap(TypedMath.add(oneRad, twoRad)), 3e45, "typed rad add");
        assertEq(Rad.unwrap(TypedMath.sub(twoRad, oneRad)), 1e45, "typed rad sub");
        assertEq(Rad.unwrap(TypedMath.min(oneRad, twoRad)), 1e45, "typed rad min");
        assertEq(Rad.unwrap(TypedMath.max(oneRad, twoRad)), 2e45, "typed rad max");
    }

    function testUnsignedSameUnitsCanUseMemberStyle() public pure {
        Wad oneWad = Wad.wrap(1e18);
        Wad twoWad = Wad.wrap(2e18);
        WadFactor oneFactor = WadFactor.wrap(1e18);
        WadFactor twoFactor = WadFactor.wrap(2e18);
        Ray oneRay = Ray.wrap(1e27);
        Ray twoRay = Ray.wrap(2e27);
        Rad oneRad = Rad.wrap(1e45);
        Rad twoRad = Rad.wrap(2e45);

        assertEq(Wad.unwrap(oneWad.add(twoWad)), 3e18, "member wad add");
        assertEq(Wad.unwrap(twoWad.sub(oneWad)), 1e18, "member wad sub");
        assertEq(Wad.unwrap(oneWad.wmul(twoFactor)), 2e18, "member wad factor mul");
        assertEq(Wad.unwrap(oneWad.wmulDown(twoFactor)), 2e18, "member wad factor mul down");
        assertEq(Wad.unwrap(twoFactor.wmul(oneWad)), 2e18, "member factor wad mul");
        assertEq(Wad.unwrap(twoFactor.wmulDown(oneWad)), 2e18, "member factor wad mul down");
        assertEq(WadFactor.unwrap(oneWad.wdiv(twoWad)), 0.5e18, "member wad ratio");
        assertEq(Wad.unwrap(oneWad.min(twoWad)), 1e18, "member wad min");
        assertEq(Wad.unwrap(oneWad.max(twoWad)), 2e18, "member wad max");
        assertEq(WadFactor.unwrap(oneFactor.add(twoFactor)), 3e18, "member factor add");
        assertEq(WadFactor.unwrap(twoFactor.sub(oneFactor)), 1e18, "member factor sub");
        assertEq(WadFactor.unwrap(oneFactor.wmul(twoFactor)), 2e18, "member factor wmul");
        assertEq(WadFactor.unwrap(oneFactor.wmulDown(twoFactor)), 2e18, "member factor wmul down");
        assertEq(WadFactor.unwrap(oneFactor.wdiv(twoFactor)), 0.5e18, "member factor wdiv");
        assertEq(WadFactor.unwrap(oneFactor.wdivDown(twoFactor)), 0.5e18, "member factor wdiv down");

        assertEq(Ray.unwrap(oneRay.add(twoRay)), 3e27, "member ray add");
        assertEq(Ray.unwrap(twoRay.sub(oneRay)), 1e27, "member ray sub");
        assertEq(Ray.unwrap(oneRay.rmul(twoRay)), 2e27, "member ray rmul");
        assertEq(Ray.unwrap(oneRay.rmulDown(twoRay)), 2e27, "member ray rmul down");
        assertEq(Ray.unwrap(oneRay.rdiv(twoRay)), 0.5e27, "member ray rdiv");
        assertEq(Ray.unwrap(oneRay.rdivDown(twoRay)), 0.5e27, "member ray rdiv down");
        assertEq(Ray.unwrap(oneRay.min(twoRay)), 1e27, "member ray min");
        assertEq(Ray.unwrap(oneRay.max(twoRay)), 2e27, "member ray max");

        assertEq(Rad.unwrap(oneRad.add(twoRad)), 3e45, "member rad add");
        assertEq(Rad.unwrap(twoRad.sub(oneRad)), 1e45, "member rad sub");
        assertEq(Rad.unwrap(oneRad.min(twoRad)), 1e45, "member rad min");
        assertEq(Rad.unwrap(oneRad.max(twoRad)), 2e45, "member rad max");
    }
}
