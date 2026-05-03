// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {PrecisionLoss, Rad, Ray, Wad, floorRay, floorWad, toRad, toRay, toWad} from "../src/TypedMath.sol";

contract TypedMathConversionsTest is Test {
    function testWideningConversionsMultiplyByScaleFactor() public pure {
        Wad twoWad = Wad.wrap(2e18);
        Ray threeRay = Ray.wrap(3e27);

        assertEq(Ray.unwrap(toRay(twoWad)), 2e27, "wad to ray");
        assertEq(Rad.unwrap(toRad(twoWad)), 2e45, "wad to rad");
        assertEq(Rad.unwrap(toRad(threeRay)), 3e45, "ray to rad");
    }

    function testExactNarrowingConversionsDivideByScaleFactor() public pure {
        Ray twoRay = Ray.wrap(2e27);
        Rad threeRad = Rad.wrap(3e45);

        assertEq(Wad.unwrap(toWad(twoRay)), 2e18, "ray to wad");
        assertEq(Ray.unwrap(toRay(threeRad)), 3e27, "rad to ray");
        assertEq(Wad.unwrap(toWad(threeRad)), 3e18, "rad to wad");
    }

    function testRayToWadRevertsWhenPrecisionWouldBeLost() public {
        vm.expectRevert(PrecisionLoss.selector);
        this.toWadFromRay(Ray.wrap(1e9 + 1));
    }

    function testRadToRayRevertsWhenPrecisionWouldBeLost() public {
        vm.expectRevert(PrecisionLoss.selector);
        this.toRayFromRad(Rad.wrap(1e18 + 1));
    }

    function testRadToWadRevertsWhenPrecisionWouldBeLost() public {
        vm.expectRevert(PrecisionLoss.selector);
        this.toWadFromRad(Rad.wrap(1e27 + 1));
    }

    function testFloorConversionsTruncateTowardZero() public pure {
        assertEq(Wad.unwrap(floorWad(Ray.wrap(1e9 + 1))), 1, "floor ray to wad");
        assertEq(Ray.unwrap(floorRay(Rad.wrap(1e18 + 1))), 1, "floor rad to ray");
        assertEq(Wad.unwrap(floorWad(Rad.wrap(1e27 + 1))), 1, "floor rad to wad");
    }

    function toWadFromRay(Ray x) external pure returns (Wad) {
        return toWad(x);
    }

    function toRayFromRad(Rad x) external pure returns (Ray) {
        return toRay(x);
    }

    function toWadFromRad(Rad x) external pure returns (Wad) {
        return toWad(x);
    }
}
