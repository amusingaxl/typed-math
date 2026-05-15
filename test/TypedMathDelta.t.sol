// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {Test, stdError} from "forge-std/Test.sol";

import {Rad, Ray, Wad} from "../src/TypedMath.sol";
import {
    RadDelta,
    RadDeltaMath,
    RayDelta,
    RayDeltaMath,
    SignedOverflow,
    TypedMathDelta,
    WadDelta,
    WadDeltaMath
} from "../src/TypedMathDelta.sol";

contract TypedMathDeltaTest is Test {
    using WadDeltaMath for Wad;
    using RayDeltaMath for Ray;
    using RadDeltaMath for Rad;

    function testWadDeltaApplication() public pure {
        Wad ten = Wad.wrap(10);
        WadDelta three = WadDelta.wrap(3);
        WadDelta negativeThree = WadDelta.wrap(-3);

        assertEq(Wad.unwrap(TypedMathDelta.add(ten, three)), 13, "typed add positive wad delta");
        assertEq(Wad.unwrap(TypedMathDelta.add(ten, negativeThree)), 7, "typed add negative wad delta");
        assertEq(Wad.unwrap(TypedMathDelta.sub(ten, three)), 7, "typed sub positive wad delta");
        assertEq(Wad.unwrap(TypedMathDelta.sub(ten, negativeThree)), 13, "typed sub negative wad delta");
        assertEq(Wad.unwrap(ten.addDelta(three)), 13, "member add positive wad delta");
        assertEq(Wad.unwrap(ten.subDelta(negativeThree)), 13, "member sub negative wad delta");
    }

    function testRayDeltaApplication() public pure {
        Ray ten = Ray.wrap(10);
        RayDelta three = RayDelta.wrap(3);
        RayDelta negativeThree = RayDelta.wrap(-3);

        assertEq(Ray.unwrap(TypedMathDelta.add(ten, three)), 13, "typed add positive ray delta");
        assertEq(Ray.unwrap(TypedMathDelta.add(ten, negativeThree)), 7, "typed add negative ray delta");
        assertEq(Ray.unwrap(TypedMathDelta.sub(ten, three)), 7, "typed sub positive ray delta");
        assertEq(Ray.unwrap(TypedMathDelta.sub(ten, negativeThree)), 13, "typed sub negative ray delta");
        assertEq(Ray.unwrap(ten.addDelta(three)), 13, "member add positive ray delta");
        assertEq(Ray.unwrap(ten.subDelta(negativeThree)), 13, "member sub negative ray delta");
    }

    function testRadDeltaApplication() public pure {
        Rad ten = Rad.wrap(10);
        RadDelta three = RadDelta.wrap(3);
        RadDelta negativeThree = RadDelta.wrap(-3);

        assertEq(Rad.unwrap(TypedMathDelta.add(ten, three)), 13, "typed add positive rad delta");
        assertEq(Rad.unwrap(TypedMathDelta.add(ten, negativeThree)), 7, "typed add negative rad delta");
        assertEq(Rad.unwrap(TypedMathDelta.sub(ten, three)), 7, "typed sub positive rad delta");
        assertEq(Rad.unwrap(TypedMathDelta.sub(ten, negativeThree)), 13, "typed sub negative rad delta");
        assertEq(Rad.unwrap(ten.addDelta(three)), 13, "member add positive rad delta");
        assertEq(Rad.unwrap(ten.subDelta(negativeThree)), 13, "member sub negative rad delta");
    }

    function testDeltaApplicationHandlesInt256MinMagnitude() public pure {
        uint256 minMagnitude = uint256(type(int256).max) + 1;

        assertEq(
            Wad.unwrap(TypedMathDelta.add(Wad.wrap(minMagnitude), WadDelta.wrap(type(int256).min))),
            0,
            "add int min wad delta"
        );
        assertEq(
            Wad.unwrap(TypedMathDelta.sub(Wad.wrap(0), WadDelta.wrap(type(int256).min))),
            minMagnitude,
            "sub int min wad delta"
        );
    }

    function testDeltaApplicationRevertsOnUnsignedBounds() public {
        vm.expectRevert(stdError.arithmeticError);
        this.wadAddDelta(1, -2);

        vm.expectRevert(stdError.arithmeticError);
        this.wadSubDelta(1, 2);

        vm.expectRevert(stdError.arithmeticError);
        this.wadAddDelta(type(uint256).max, 1);

        vm.expectRevert(stdError.arithmeticError);
        this.wadSubDelta(type(uint256).max, -1);
    }

    function testUnsignedBySignedDeltaMultiplicationReturnsRadDelta() public pure {
        Ray threeRay = Ray.wrap(3e27);
        Wad twoWad = Wad.wrap(2e18);
        WadDelta positiveWadDelta = WadDelta.wrap(2e18);
        WadDelta negativeWadDelta = WadDelta.wrap(-2e18);
        RayDelta positiveRayDelta = RayDelta.wrap(3e27);
        RayDelta negativeRayDelta = RayDelta.wrap(-3e27);

        assertEq(RadDelta.unwrap(TypedMathDelta.mul(threeRay, positiveWadDelta)), 6e45, "typed ray wad delta");
        assertEq(RadDelta.unwrap(TypedMathDelta.mul(threeRay, negativeWadDelta)), -6e45, "typed ray negative wad delta");
        assertEq(RadDelta.unwrap(threeRay.mulDelta(positiveWadDelta)), 6e45, "member ray wad delta");
        assertEq(RadDelta.unwrap(threeRay.mulDelta(negativeWadDelta)), -6e45, "member ray negative wad delta");
        assertEq(RadDelta.unwrap(TypedMathDelta.mul(twoWad, positiveRayDelta)), 6e45, "typed wad ray delta");
        assertEq(RadDelta.unwrap(TypedMathDelta.mul(twoWad, negativeRayDelta)), -6e45, "typed wad negative ray delta");
        assertEq(RadDelta.unwrap(twoWad.mulDelta(positiveRayDelta)), 6e45, "member wad ray delta");
        assertEq(RadDelta.unwrap(twoWad.mulDelta(negativeRayDelta)), -6e45, "member wad negative ray delta");
    }

    function testSignedDeltaMultiplicationBoundaries() public {
        uint256 minMagnitude = uint256(type(int256).max) + 1;

        assertEq(
            RadDelta.unwrap(TypedMathDelta.mul(Ray.wrap(uint256(type(int256).max)), WadDelta.wrap(1))),
            type(int256).max,
            "max positive signed product"
        );
        assertEq(
            RadDelta.unwrap(TypedMathDelta.mul(Ray.wrap(1), WadDelta.wrap(type(int256).min))),
            type(int256).min,
            "min negative signed product"
        );

        vm.expectRevert(SignedOverflow.selector);
        this.rayMulWadDelta(minMagnitude, 1);

        vm.expectRevert(SignedOverflow.selector);
        this.rayMulWadDelta(2, type(int256).min);
    }

    function testVatLikeDeltas() public pure {
        Wad ink = Wad.wrap(5e18);
        Wad art = Wad.wrap(10e18);
        Ray rate = Ray.wrap(2e27);
        Rad debt = Rad.wrap(20e45);

        WadDelta dink = WadDelta.wrap(-1e18);
        WadDelta dart = WadDelta.wrap(3e18);
        RayDelta rateDelta = RayDelta.wrap(-0.5e27);

        ink = ink.addDelta(dink);
        art = art.addDelta(dart);
        debt = debt.addDelta(rate.mulDelta(dart));
        rate = rate.addDelta(rateDelta);
        debt = debt.addDelta(art.mulDelta(rateDelta));

        assertEq(Wad.unwrap(ink), 4e18, "vat-like ink");
        assertEq(Wad.unwrap(art), 13e18, "vat-like art");
        assertEq(Ray.unwrap(rate), 1.5e27, "vat-like rate");
        assertEq(Rad.unwrap(debt), 19.5e45, "vat-like debt");
    }

    function testFuzzWadDeltaAddMatchesSignedOracle(uint128 x, int128 delta) public {
        if (delta >= 0) {
            assertEq(
                Wad.unwrap(TypedMathDelta.add(Wad.wrap(x), WadDelta.wrap(delta))),
                uint256(x) + uint256(uint128(delta)),
                "fuzz wad add positive delta"
            );
            return;
        }

        uint256 magnitude = _magnitude(delta);
        if (uint256(x) >= magnitude) {
            assertEq(
                Wad.unwrap(TypedMathDelta.add(Wad.wrap(x), WadDelta.wrap(delta))),
                uint256(x) - magnitude,
                "fuzz wad add negative delta"
            );
        } else {
            vm.expectRevert(stdError.arithmeticError);
            this.wadAddDelta(x, delta);
        }
    }

    function testFuzzRadDeltaSubMatchesSignedOracle(uint128 x, int128 delta) public {
        if (delta >= 0) {
            if (uint256(x) >= uint256(uint128(delta))) {
                assertEq(
                    Rad.unwrap(TypedMathDelta.sub(Rad.wrap(x), RadDelta.wrap(delta))),
                    uint256(x) - uint256(uint128(delta)),
                    "fuzz rad sub positive delta"
                );
            } else {
                vm.expectRevert(stdError.arithmeticError);
                this.radSubDelta(x, delta);
            }
            return;
        }

        uint256 magnitude = _magnitude(delta);
        assertEq(
            Rad.unwrap(TypedMathDelta.sub(Rad.wrap(x), RadDelta.wrap(delta))),
            uint256(x) + magnitude,
            "fuzz rad sub negative delta"
        );
    }

    function testFuzzDeltaMultiplicationMatchesSignedOracle(uint64 x, int64 delta) public pure {
        int256 expected = int256(uint256(x)) * int256(delta);

        assertEq(
            RadDelta.unwrap(TypedMathDelta.mul(Ray.wrap(x), WadDelta.wrap(delta))),
            expected,
            "fuzz ray wad delta product"
        );
        assertEq(
            RadDelta.unwrap(TypedMathDelta.mul(Wad.wrap(x), RayDelta.wrap(delta))),
            expected,
            "fuzz wad ray delta product"
        );
    }

    function wadAddDelta(uint256 x, int256 delta) external pure returns (uint256) {
        return Wad.unwrap(TypedMathDelta.add(Wad.wrap(x), WadDelta.wrap(delta)));
    }

    function wadSubDelta(uint256 x, int256 delta) external pure returns (uint256) {
        return Wad.unwrap(TypedMathDelta.sub(Wad.wrap(x), WadDelta.wrap(delta)));
    }

    function rayMulWadDelta(uint256 x, int256 delta) external pure returns (int256) {
        return RadDelta.unwrap(TypedMathDelta.mul(Ray.wrap(x), WadDelta.wrap(delta)));
    }

    function radSubDelta(uint256 x, int256 delta) external pure returns (uint256) {
        return Rad.unwrap(TypedMathDelta.sub(Rad.wrap(x), RadDelta.wrap(delta)));
    }

    function _magnitude(int256 x) internal pure returns (uint256) {
        return x >= 0 ? uint256(x) : uint256(-(x + 1)) + 1;
    }
}
