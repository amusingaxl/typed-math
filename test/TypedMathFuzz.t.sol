// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {
    Rad,
    DivisionByZero,
    PrecisionLoss,
    Ray,
    TypedMath,
    RAY,
    WAD,
    WAD_TO_RAD,
    WAD_TO_RAY,
    Wad
} from "../src/TypedMath.sol";

contract TypedMathFuzzTest is Test {
    function testFuzzWadSameUnitArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        uint256 y = yRaw;
        uint256 x = bound(xRaw, 0, _maxUnsignedMulInput(y, WAD / 2));

        Wad xWad = Wad.wrap(x);
        Wad yWad = Wad.wrap(y);
        uint256 expectedMul = _roundUnsignedMulDiv(x, y, WAD);
        assertEq(Wad.unwrap(xWad * yWad), expectedMul, "operator wad mul");
        assertEq(Wad.unwrap(xWad.mul(yWad)), expectedMul, "member wad mul");
        assertEq(Wad.unwrap(TypedMath.mul(xWad, yWad)), expectedMul, "typed wad mul");

        uint256 denominator = bound(yRaw, 1, type(uint256).max);
        uint256 dividend = bound(xRaw, 0, (type(uint256).max - denominator / 2) / WAD);
        Wad dividendWad = Wad.wrap(dividend);
        Wad denominatorWad = Wad.wrap(denominator);
        uint256 expectedDiv = (dividend * WAD + denominator / 2) / denominator;
        assertEq(Wad.unwrap(dividendWad / denominatorWad), expectedDiv, "operator wad div");
        assertEq(Wad.unwrap(dividendWad.div(denominatorWad)), expectedDiv, "member wad div");
        assertEq(Wad.unwrap(TypedMath.div(dividendWad, denominatorWad)), expectedDiv, "typed wad div");

        uint256 divUpDividend = bound(xRaw, 0, type(uint256).max / WAD);
        uint256 expectedDivUp = _ceilDiv(divUpDividend * WAD, denominator);
        assertEq(Wad.unwrap(Wad.wrap(divUpDividend).divUp(denominatorWad)), expectedDivUp, "member wad div up");
        assertEq(
            Wad.unwrap(TypedMath.divUp(Wad.wrap(divUpDividend), denominatorWad)), expectedDivUp, "typed wad div up"
        );
    }

    function testFuzzRaySameUnitArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        uint256 y = yRaw;
        uint256 x = bound(xRaw, 0, _maxUnsignedMulInput(y, RAY / 2));

        Ray xRay = Ray.wrap(x);
        Ray yRay = Ray.wrap(y);
        uint256 expectedMul = _roundUnsignedMulDiv(x, y, RAY);
        assertEq(Ray.unwrap(xRay * yRay), expectedMul, "operator ray mul");
        assertEq(Ray.unwrap(xRay.mul(yRay)), expectedMul, "member ray mul");
        assertEq(Ray.unwrap(TypedMath.mul(xRay, yRay)), expectedMul, "typed ray mul");

        uint256 denominator = bound(yRaw, 1, type(uint256).max);
        uint256 dividend = bound(xRaw, 0, (type(uint256).max - denominator / 2) / RAY);
        Ray dividendRay = Ray.wrap(dividend);
        Ray denominatorRay = Ray.wrap(denominator);
        uint256 expectedDiv = (dividend * RAY + denominator / 2) / denominator;
        assertEq(Ray.unwrap(dividendRay / denominatorRay), expectedDiv, "operator ray div");
        assertEq(Ray.unwrap(dividendRay.div(denominatorRay)), expectedDiv, "member ray div");
        assertEq(Ray.unwrap(TypedMath.div(dividendRay, denominatorRay)), expectedDiv, "typed ray div");

        uint256 divUpDividend = bound(xRaw, 0, type(uint256).max / RAY);
        uint256 expectedDivUp = _ceilDiv(divUpDividend * RAY, denominator);
        assertEq(Ray.unwrap(Ray.wrap(divUpDividend).divUp(denominatorRay)), expectedDivUp, "member ray div up");
        assertEq(
            Ray.unwrap(TypedMath.divUp(Ray.wrap(divUpDividend), denominatorRay)), expectedDivUp, "typed ray div up"
        );
    }

    function testFuzzRadSameUnitArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        uint256 x = xRaw;
        uint256 yAdd = bound(yRaw, 0, type(uint256).max - x);
        uint256 ySub = bound(yRaw, 0, x);

        assertEq(Rad.unwrap(Rad.wrap(x).add(Rad.wrap(yAdd))), x + yAdd, "member rad add");
        assertEq(Rad.unwrap(TypedMath.add(Rad.wrap(x), Rad.wrap(yAdd))), x + yAdd, "typed rad add");
        assertEq(Rad.unwrap(Rad.wrap(x).sub(Rad.wrap(ySub))), x - ySub, "member rad sub");
        assertEq(Rad.unwrap(TypedMath.sub(Rad.wrap(x), Rad.wrap(ySub))), x - ySub, "typed rad sub");
        assertEq(Rad.unwrap(Rad.wrap(x).min(Rad.wrap(yRaw))), x < yRaw ? x : yRaw, "member rad min");
        assertEq(Rad.unwrap(TypedMath.min(Rad.wrap(x), Rad.wrap(yRaw))), x < yRaw ? x : yRaw, "typed rad min");
        assertEq(Rad.unwrap(Rad.wrap(x).max(Rad.wrap(yRaw))), x > yRaw ? x : yRaw, "member rad max");
        assertEq(Rad.unwrap(TypedMath.max(Rad.wrap(x), Rad.wrap(yRaw))), x > yRaw ? x : yRaw, "typed rad max");
    }

    function testFuzzUnsignedSameUnitAddSubFullDomain(uint256 xRaw, uint256 yRaw) public pure {
        uint256 x = xRaw;
        uint256 yAdd = bound(yRaw, 0, type(uint256).max - x);
        uint256 ySub = bound(yRaw, 0, x);

        assertEq(Wad.unwrap(Wad.wrap(x).add(Wad.wrap(yAdd))), x + yAdd, "member wad add");
        assertEq(Wad.unwrap(TypedMath.add(Wad.wrap(x), Wad.wrap(yAdd))), x + yAdd, "typed wad add");
        assertEq(Wad.unwrap(Wad.wrap(x).sub(Wad.wrap(ySub))), x - ySub, "member wad sub");
        assertEq(Wad.unwrap(TypedMath.sub(Wad.wrap(x), Wad.wrap(ySub))), x - ySub, "typed wad sub");
        assertEq(Wad.unwrap(Wad.wrap(x).min(Wad.wrap(yRaw))), x < yRaw ? x : yRaw, "member wad min");
        assertEq(Wad.unwrap(TypedMath.min(Wad.wrap(x), Wad.wrap(yRaw))), x < yRaw ? x : yRaw, "typed wad min");
        assertEq(Wad.unwrap(Wad.wrap(x).max(Wad.wrap(yRaw))), x > yRaw ? x : yRaw, "member wad max");
        assertEq(Wad.unwrap(TypedMath.max(Wad.wrap(x), Wad.wrap(yRaw))), x > yRaw ? x : yRaw, "typed wad max");

        assertEq(Ray.unwrap(Ray.wrap(x).add(Ray.wrap(yAdd))), x + yAdd, "member ray add");
        assertEq(Ray.unwrap(TypedMath.add(Ray.wrap(x), Ray.wrap(yAdd))), x + yAdd, "typed ray add");
        assertEq(Ray.unwrap(Ray.wrap(x).sub(Ray.wrap(ySub))), x - ySub, "member ray sub");
        assertEq(Ray.unwrap(TypedMath.sub(Ray.wrap(x), Ray.wrap(ySub))), x - ySub, "typed ray sub");
        assertEq(Ray.unwrap(Ray.wrap(x).min(Ray.wrap(yRaw))), x < yRaw ? x : yRaw, "member ray min");
        assertEq(Ray.unwrap(TypedMath.min(Ray.wrap(x), Ray.wrap(yRaw))), x < yRaw ? x : yRaw, "typed ray min");
        assertEq(Ray.unwrap(Ray.wrap(x).max(Ray.wrap(yRaw))), x > yRaw ? x : yRaw, "member ray max");
        assertEq(Ray.unwrap(TypedMath.max(Ray.wrap(x), Ray.wrap(yRaw))), x > yRaw ? x : yRaw, "typed ray max");
    }

    function testFuzzUnsignedCrossUnitArithmetic(uint256 wadRaw, uint256 rayRaw, uint256 radRaw) public pure {
        uint256 ray = rayRaw;
        uint256 wad = bound(wadRaw, 0, ray == 0 ? type(uint256).max : type(uint256).max / ray);
        uint256 rad = radRaw;

        Wad wadValue = Wad.wrap(wad);
        Ray rayValue = Ray.wrap(ray);
        Rad radValue = Rad.wrap(rad);

        assertEq(Rad.unwrap(wadValue.mul(rayValue)), wad * ray, "member wad ray");
        assertEq(Rad.unwrap(TypedMath.mul(wadValue, rayValue)), wad * ray, "typed wad ray");
        assertEq(Rad.unwrap(rayValue.mul(wadValue)), ray * wad, "member ray wad");
        assertEq(Rad.unwrap(TypedMath.mul(rayValue, wadValue)), ray * wad, "typed ray wad");

        uint256 rayDenominator = bound(rayRaw, 1, type(uint256).max);
        assertEq(Wad.unwrap(radValue.div(Ray.wrap(rayDenominator))), rad / rayDenominator, "member rad ray");
        assertEq(Wad.unwrap(TypedMath.div(radValue, Ray.wrap(rayDenominator))), rad / rayDenominator, "typed rad ray");
        assertEq(
            Wad.unwrap(radValue.divUp(Ray.wrap(rayDenominator))), _ceilDiv(rad, rayDenominator), "member rad ray div up"
        );
        assertEq(
            Wad.unwrap(TypedMath.divUp(radValue, Ray.wrap(rayDenominator))),
            _ceilDiv(rad, rayDenominator),
            "typed rad ray div up"
        );

        uint256 wadDenominator = bound(wadRaw, 1, type(uint256).max);
        assertEq(Ray.unwrap(radValue.div(Wad.wrap(wadDenominator))), rad / wadDenominator, "member rad wad");
        assertEq(Ray.unwrap(TypedMath.div(radValue, Wad.wrap(wadDenominator))), rad / wadDenominator, "typed rad wad");
        assertEq(
            Ray.unwrap(radValue.divUp(Wad.wrap(wadDenominator))), _ceilDiv(rad, wadDenominator), "member rad wad div up"
        );
        assertEq(
            Ray.unwrap(TypedMath.divUp(radValue, Wad.wrap(wadDenominator))),
            _ceilDiv(rad, wadDenominator),
            "typed rad wad div up"
        );
    }

    function testFuzzUnsignedConversions(uint256 valueRaw, uint256 dustRaw) public pure {
        uint256 value = bound(valueRaw, 0, type(uint256).max / WAD_TO_RAD);
        uint256 dust = dustRaw % WAD_TO_RAY;

        Wad wad = Wad.wrap(value);
        Ray exactRay = Ray.wrap(value * WAD_TO_RAY);
        Rad exactRad = Rad.wrap(value * WAD_TO_RAD);
        Ray dustyRay = Ray.wrap(value * WAD_TO_RAY + dust);
        Rad dustyRad = Rad.wrap(value * WAD_TO_RAD + dust);

        assertEq(Ray.unwrap(TypedMath.toRay(wad)), value * WAD_TO_RAY, "wad to ray");
        assertEq(Rad.unwrap(TypedMath.toRad(wad)), value * WAD_TO_RAD, "wad to rad");
        assertEq(Wad.unwrap(TypedMath.toWad(exactRay)), value, "ray to wad exact");
        assertEq(Wad.unwrap(TypedMath.toWad(exactRad)), value, "rad to wad exact");
        assertEq(Ray.unwrap(TypedMath.toRay(Rad.wrap(value * 1e18))), value, "rad to ray exact");

        assertEq(Wad.unwrap(TypedMath.truncWad(dustyRay)), value, "trunc ray to wad");
        assertEq(Wad.unwrap(TypedMath.truncWad(dustyRad)), value, "trunc rad to wad");
        assertEq(Ray.unwrap(TypedMath.truncRay(Rad.wrap(value * 1e18 + dust))), value, "trunc rad to ray");
    }

    function testFuzzUnsignedExactConversionsRejectPrecisionLoss(uint256 valueRaw, uint256 dustRaw) public {
        uint256 value = bound(valueRaw, 0, (type(uint256).max - WAD_TO_RAD) / WAD_TO_RAD);
        uint256 rayDust = dustRaw % (WAD_TO_RAY - 1) + 1;
        uint256 radRayDust = dustRaw % (1e18 - 1) + 1;
        uint256 radWadDust = dustRaw % (WAD_TO_RAD - 1) + 1;

        vm.expectRevert(PrecisionLoss.selector);
        this.toWadFromRay(Ray.wrap(value * WAD_TO_RAY + rayDust));

        vm.expectRevert(PrecisionLoss.selector);
        this.toRayFromRad(Rad.wrap(value * 1e18 + radRayDust));

        vm.expectRevert(PrecisionLoss.selector);
        this.toWadFromRad(Rad.wrap(value * WAD_TO_RAD + radWadDust));
    }

    function testFuzzUnsignedComparisons(uint256 xRaw, uint256 yRaw) public pure {
        uint256 x = xRaw;
        uint256 y = yRaw;

        Wad xWad = Wad.wrap(x);
        Wad yWad = Wad.wrap(y);
        Ray xRay = Ray.wrap(x);
        Ray yRay = Ray.wrap(y);
        Rad xRad = Rad.wrap(x);
        Rad yRad = Rad.wrap(y);

        assertEq(xWad == yWad, x == y, "wad eq");
        assertEq(xWad != yWad, x != y, "wad neq");
        assertEq(xWad < yWad, x < y, "wad lt");
        assertEq(xWad <= yWad, x <= y, "wad lte");
        assertEq(xWad > yWad, x > y, "wad gt");
        assertEq(xWad >= yWad, x >= y, "wad gte");

        assertEq(xRay == yRay, x == y, "ray eq");
        assertEq(xRay != yRay, x != y, "ray neq");
        assertEq(xRay < yRay, x < y, "ray lt");
        assertEq(xRay <= yRay, x <= y, "ray lte");
        assertEq(xRay > yRay, x > y, "ray gt");
        assertEq(xRay >= yRay, x >= y, "ray gte");

        assertEq(xRad == yRad, x == y, "rad eq");
        assertEq(xRad != yRad, x != y, "rad neq");
        assertEq(xRad < yRad, x < y, "rad lt");
        assertEq(xRad <= yRad, x <= y, "rad lte");
        assertEq(xRad > yRad, x > y, "rad gt");
        assertEq(xRad >= yRad, x >= y, "rad gte");
    }

    function testDivisionByZeroReverts() public {
        vm.expectRevert(DivisionByZero.selector);
        this.divWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divUpWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divUpRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRadByZeroRay(Rad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRadByZeroWad(Rad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divUpRadByZeroRay(Rad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divUpRadByZeroWad(Rad.wrap(1));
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

    function divWadByZero(Wad x) external pure returns (Wad) {
        return x / Wad.wrap(0);
    }

    function divRayByZero(Ray x) external pure returns (Ray) {
        return x / Ray.wrap(0);
    }

    function divUpWadByZero(Wad x) external pure returns (Wad) {
        return x.divUp(Wad.wrap(0));
    }

    function divUpRayByZero(Ray x) external pure returns (Ray) {
        return x.divUp(Ray.wrap(0));
    }

    function divRadByZeroRay(Rad x) external pure returns (Wad) {
        return x.div(Ray.wrap(0));
    }

    function divRadByZeroWad(Rad x) external pure returns (Ray) {
        return x.div(Wad.wrap(0));
    }

    function divUpRadByZeroRay(Rad x) external pure returns (Wad) {
        return x.divUp(Ray.wrap(0));
    }

    function divUpRadByZeroWad(Rad x) external pure returns (Ray) {
        return x.divUp(Wad.wrap(0));
    }

    function _maxUnsignedMulInput(uint256 y, uint256 roundingBump) internal pure returns (uint256) {
        if (y == 0) return type(uint256).max;
        return (type(uint256).max - roundingBump) / y;
    }

    function _roundUnsignedMulDiv(uint256 x, uint256 y, uint256 scale) internal pure returns (uint256) {
        return (x * y + scale / 2) / scale;
    }

    function _ceilDiv(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }
}
