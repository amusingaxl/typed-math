// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {PrecisionLoss, Rad, Ray, TypedMath, Wad} from "../src/TypedMath.sol";

contract TypedMathConversionsTest is Test {
    function testRawUnsignedConversionsMultiplyByUnitScale() public pure {
        assertEq(Wad.unwrap(TypedMath.toWad(1)), 1e18, "raw to wad");
        assertEq(Ray.unwrap(TypedMath.toRay(1)), 1e27, "raw to ray");
        assertEq(Rad.unwrap(TypedMath.toRad(1)), 1e45, "raw to rad");
    }

    function testWideningConversionsMultiplyByScaleFactor() public pure {
        Wad twoWad = Wad.wrap(2e18);
        Ray threeRay = Ray.wrap(3e27);

        assertEq(Ray.unwrap(TypedMath.toRay(twoWad)), 2e27, "wad to ray");
        assertEq(Rad.unwrap(TypedMath.toRad(twoWad)), 2e45, "wad to rad");
        assertEq(Rad.unwrap(TypedMath.toRad(threeRay)), 3e45, "ray to rad");
    }

    function testExactNarrowingConversionsDivideByScaleFactor() public pure {
        Ray twoRay = Ray.wrap(2e27);
        Rad threeRad = Rad.wrap(3e45);

        assertEq(Wad.unwrap(TypedMath.toWad(twoRay)), 2e18, "ray to wad");
        assertEq(Ray.unwrap(TypedMath.toRay(threeRad)), 3e27, "rad to ray");
        assertEq(Wad.unwrap(TypedMath.toWad(threeRad)), 3e18, "rad to wad");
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

    function testTruncConversionsTruncateTowardZero() public pure {
        assertEq(Wad.unwrap(TypedMath.truncWad(Ray.wrap(1e9 + 1))), 1, "trunc ray to wad");
        assertEq(Ray.unwrap(TypedMath.truncRay(Rad.wrap(1e18 + 1))), 1, "trunc rad to ray");
        assertEq(Wad.unwrap(TypedMath.truncWad(Rad.wrap(1e27 + 1))), 1, "trunc rad to wad");
    }

    function toWadFromRay(Ray x) external pure returns (Wad) {
        return TypedMath.toWad(x);
    }

    function toRayFromRad(Rad x) external pure returns (Ray) {
        return TypedMath.toRay(x);
    }

    function toWadFromRad(Rad x) external pure returns (Wad) {
        return TypedMath.toWad(x);
    }
}
