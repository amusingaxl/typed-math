// SPDX-License-Identifier: AGPL-3.0-or-later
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
    Wad,
    WadFactor
} from "../src/TypedMath.sol";

contract TypedMathFuzzTest is Test {
    function testFuzzWadFactorArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        _assertWadFactorMulFuzz(xRaw, yRaw);
        _assertWadFactorDivFuzz(xRaw, yRaw);
    }

    function _assertWadFactorMulFuzz(uint256 xRaw, uint256 yRaw) internal pure {
        uint256 y = yRaw;
        uint256 x = bound(xRaw, 0, _maxUnsignedMulInput(y, WAD / 2));

        WadFactor xFactor = WadFactor.wrap(x);
        WadFactor yFactor = WadFactor.wrap(y);
        uint256 expectedMul = _roundUnsignedMulDiv(x, y, WAD);
        uint256 expectedMulDown = x * y / WAD;
        assertEq(WadFactor.unwrap(xFactor * yFactor), expectedMulDown, "operator factor mul down");
        assertEq(WadFactor.unwrap(xFactor.wmul(yFactor)), expectedMul, "member factor wmul");
        assertEq(WadFactor.unwrap(TypedMath.wmul(xFactor, yFactor)), expectedMul, "typed factor wmul");
        assertEq(WadFactor.unwrap(xFactor.wmulDown(yFactor)), expectedMulDown, "member factor wmul down");
        assertEq(WadFactor.unwrap(TypedMath.wmulDown(xFactor, yFactor)), expectedMulDown, "typed factor wmul down");
    }

    function _assertWadFactorDivFuzz(uint256 xRaw, uint256 yRaw) internal pure {
        uint256 denominator = bound(yRaw, 1, type(uint256).max);
        uint256 dividend = bound(xRaw, 0, (type(uint256).max - denominator / 2) / WAD);
        WadFactor dividendFactor = WadFactor.wrap(dividend);
        WadFactor denominatorFactor = WadFactor.wrap(denominator);
        uint256 expectedDiv = (dividend * WAD + denominator / 2) / denominator;
        uint256 scaledDividend = dividend * WAD;
        uint256 expectedDivDown = scaledDividend / denominator;
        uint256 expectedDivDownMod = scaledDividend % denominator;
        assertEq(WadFactor.unwrap(dividendFactor / denominatorFactor), expectedDivDown, "operator factor div down");
        assertEq(WadFactor.unwrap(dividendFactor.wdiv(denominatorFactor)), expectedDiv, "member factor wdiv");
        assertEq(WadFactor.unwrap(TypedMath.wdiv(dividendFactor, denominatorFactor)), expectedDiv, "typed factor wdiv");
        assertEq(
            WadFactor.unwrap(dividendFactor.wdivDown(denominatorFactor)), expectedDivDown, "member factor wdiv down"
        );
        assertEq(
            WadFactor.unwrap(TypedMath.wdivDown(dividendFactor, denominatorFactor)),
            expectedDivDown,
            "typed factor wdiv down"
        );
        assertEq(dividendFactor.wdivDownMod(denominatorFactor), expectedDivDownMod, "member factor wdown mod");
        assertEq(TypedMath.wdivDownMod(dividendFactor, denominatorFactor), expectedDivDownMod, "typed factor wdown mod");
        assertEq(scaledDividend, denominator * expectedDivDown + expectedDivDownMod, "factor div reconstruction");
        assertLt(expectedDivDownMod, denominator, "factor div remainder bound");

        uint256 divUpDividend = bound(xRaw, 0, type(uint256).max / WAD);
        uint256 expectedDivUp = _ceilDiv(divUpDividend * WAD, denominator);
        assertEq(
            WadFactor.unwrap(WadFactor.wrap(divUpDividend).wdivUp(denominatorFactor)),
            expectedDivUp,
            "member factor div up"
        );
        assertEq(
            WadFactor.unwrap(TypedMath.wdivUp(WadFactor.wrap(divUpDividend), denominatorFactor)),
            expectedDivUp,
            "typed factor div up"
        );
    }

    function testFuzzWadQuantityRatios(uint256 xRaw, uint256 yRaw) public pure {
        uint256 denominator = bound(yRaw, 1, type(uint256).max);
        uint256 dividend = bound(xRaw, 0, (type(uint256).max - denominator / 2) / WAD);
        uint256 expectedDiv = (dividend * WAD + denominator / 2) / denominator;
        uint256 scaledDividend = dividend * WAD;
        uint256 expectedDivDown = scaledDividend / denominator;
        uint256 expectedDivDownMod = scaledDividend % denominator;

        assertEq(WadFactor.unwrap(Wad.wrap(dividend).wdiv(Wad.wrap(denominator))), expectedDiv, "member wad ratio");
        assertEq(
            WadFactor.unwrap(TypedMath.wdiv(Wad.wrap(dividend), Wad.wrap(denominator))), expectedDiv, "typed wad ratio"
        );
        assertEq(
            WadFactor.unwrap(Wad.wrap(dividend).wdivDown(Wad.wrap(denominator))),
            expectedDivDown,
            "member wad ratio down"
        );
        assertEq(
            WadFactor.unwrap(TypedMath.wdivDown(Wad.wrap(dividend), Wad.wrap(denominator))),
            expectedDivDown,
            "typed wad ratio down"
        );
        assertEq(Wad.wrap(dividend).wdivDownMod(Wad.wrap(denominator)), expectedDivDownMod, "member wad ratio mod");
        assertEq(
            TypedMath.wdivDownMod(Wad.wrap(dividend), Wad.wrap(denominator)), expectedDivDownMod, "typed wad ratio mod"
        );
        assertEq(scaledDividend, denominator * expectedDivDown + expectedDivDownMod, "wad ratio reconstruction");
        assertLt(expectedDivDownMod, denominator, "wad ratio remainder bound");

        uint256 divUpDividend = bound(xRaw, 0, type(uint256).max / WAD);
        uint256 expectedDivUp = _ceilDiv(divUpDividend * WAD, denominator);
        assertEq(
            WadFactor.unwrap(Wad.wrap(divUpDividend).wdivUp(Wad.wrap(denominator))),
            expectedDivUp,
            "member wad ratio div up"
        );
        assertEq(
            WadFactor.unwrap(TypedMath.wdivUp(Wad.wrap(divUpDividend), Wad.wrap(denominator))),
            expectedDivUp,
            "typed wad ratio div up"
        );
    }

    function testFuzzRaySameUnitArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        _assertRayMulFuzz(xRaw, yRaw);
        _assertRayDivFuzz(xRaw, yRaw);
    }

    function _assertRayMulFuzz(uint256 xRaw, uint256 yRaw) internal pure {
        uint256 y = yRaw;
        uint256 x = bound(xRaw, 0, _maxUnsignedMulInput(y, RAY / 2));

        Ray xRay = Ray.wrap(x);
        Ray yRay = Ray.wrap(y);
        uint256 expectedMul = _roundUnsignedMulDiv(x, y, RAY);
        uint256 expectedMulDown = x * y / RAY;
        assertEq(Ray.unwrap(xRay * yRay), expectedMulDown, "operator ray mul down");
        assertEq(Ray.unwrap(xRay.rmul(yRay)), expectedMul, "member ray rmul");
        assertEq(Ray.unwrap(TypedMath.rmul(xRay, yRay)), expectedMul, "typed ray rmul");
        assertEq(Ray.unwrap(xRay.rmulDown(yRay)), expectedMulDown, "member ray rmul down");
        assertEq(Ray.unwrap(TypedMath.rmulDown(xRay, yRay)), expectedMulDown, "typed ray rmul down");
    }

    function _assertRayDivFuzz(uint256 xRaw, uint256 yRaw) internal pure {
        uint256 denominator = bound(yRaw, 1, type(uint256).max);
        uint256 dividend = bound(xRaw, 0, (type(uint256).max - denominator / 2) / RAY);
        Ray dividendRay = Ray.wrap(dividend);
        Ray denominatorRay = Ray.wrap(denominator);
        uint256 expectedDiv = (dividend * RAY + denominator / 2) / denominator;
        uint256 scaledDividend = dividend * RAY;
        uint256 expectedDivDown = scaledDividend / denominator;
        uint256 expectedDivDownMod = scaledDividend % denominator;
        assertEq(Ray.unwrap(dividendRay / denominatorRay), expectedDivDown, "operator ray div down");
        assertEq(Ray.unwrap(dividendRay.rdiv(denominatorRay)), expectedDiv, "member ray rdiv");
        assertEq(Ray.unwrap(TypedMath.rdiv(dividendRay, denominatorRay)), expectedDiv, "typed ray rdiv");
        assertEq(Ray.unwrap(dividendRay.rdivDown(denominatorRay)), expectedDivDown, "member ray rdiv down");
        assertEq(Ray.unwrap(TypedMath.rdivDown(dividendRay, denominatorRay)), expectedDivDown, "typed ray rdiv down");
        assertEq(dividendRay.rdivDownMod(denominatorRay), expectedDivDownMod, "member ray rdown mod");
        assertEq(TypedMath.rdivDownMod(dividendRay, denominatorRay), expectedDivDownMod, "typed ray rdown mod");
        assertEq(scaledDividend, denominator * expectedDivDown + expectedDivDownMod, "ray div reconstruction");
        assertLt(expectedDivDownMod, denominator, "ray div remainder bound");

        uint256 divUpDividend = bound(xRaw, 0, type(uint256).max / RAY);
        uint256 expectedDivUp = _ceilDiv(divUpDividend * RAY, denominator);
        assertEq(Ray.unwrap(Ray.wrap(divUpDividend).rdivUp(denominatorRay)), expectedDivUp, "member ray div up");
        assertEq(
            Ray.unwrap(TypedMath.rdivUp(Ray.wrap(divUpDividend), denominatorRay)), expectedDivUp, "typed ray div up"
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

    function testFuzzWadFactorScaling(uint256 amountRaw, uint256 factorRaw) public pure {
        uint256 factor = factorRaw;
        uint256 wadAmount = bound(amountRaw, 0, _maxUnsignedMulInput(factor, WAD / 2));
        uint256 expectedWad = _roundUnsignedMulDiv(wadAmount, factor, WAD);
        uint256 expectedWadDown = wadAmount * factor / WAD;
        assertEq(Wad.unwrap(Wad.wrap(wadAmount).wmul(WadFactor.wrap(factor))), expectedWad, "member wad factor");
        assertEq(Wad.unwrap(WadFactor.wrap(factor).wmul(Wad.wrap(wadAmount))), expectedWad, "member factor wad");
        assertEq(
            Wad.unwrap(Wad.wrap(wadAmount).wmulDown(WadFactor.wrap(factor))), expectedWadDown, "member wad factor down"
        );
        assertEq(
            Wad.unwrap(WadFactor.wrap(factor).wmulDown(Wad.wrap(wadAmount))), expectedWadDown, "member factor wad down"
        );
        assertEq(
            Wad.unwrap(TypedMath.wmul(Wad.wrap(wadAmount), WadFactor.wrap(factor))), expectedWad, "typed wad factor"
        );
        assertEq(
            Wad.unwrap(TypedMath.wmul(WadFactor.wrap(factor), Wad.wrap(wadAmount))), expectedWad, "typed factor wad"
        );
        assertEq(
            Wad.unwrap(TypedMath.wmulDown(Wad.wrap(wadAmount), WadFactor.wrap(factor))),
            expectedWadDown,
            "typed wad factor down"
        );
        assertEq(
            Wad.unwrap(TypedMath.wmulDown(WadFactor.wrap(factor), Wad.wrap(wadAmount))),
            expectedWadDown,
            "typed factor wad down"
        );

        uint256 denominator = bound(factorRaw, 1, type(uint256).max);

        uint256 wadDividend = bound(amountRaw, 0, (type(uint256).max - denominator / 2) / WAD);
        uint256 expectedWadDiv = (wadDividend * WAD + denominator / 2) / denominator;
        uint256 expectedWadDivDown = wadDividend * WAD / denominator;
        assertEq(
            Wad.unwrap(Wad.wrap(wadDividend).wdiv(WadFactor.wrap(denominator))), expectedWadDiv, "member wad factor div"
        );
        assertEq(
            Wad.unwrap(TypedMath.wdiv(Wad.wrap(wadDividend), WadFactor.wrap(denominator))),
            expectedWadDiv,
            "typed wad factor div"
        );
        assertEq(
            Wad.unwrap(Wad.wrap(wadDividend).wdivDown(WadFactor.wrap(denominator))),
            expectedWadDivDown,
            "member wad factor div down"
        );
        assertEq(
            Wad.unwrap(TypedMath.wdivDown(Wad.wrap(wadDividend), WadFactor.wrap(denominator))),
            expectedWadDivDown,
            "typed wad factor div down"
        );

        uint256 wadDivUpDividend = bound(amountRaw, 0, type(uint256).max / WAD);
        uint256 expectedWadDivUp = _ceilDiv(wadDivUpDividend * WAD, denominator);
        assertEq(
            Wad.unwrap(Wad.wrap(wadDivUpDividend).wdivUp(WadFactor.wrap(denominator))),
            expectedWadDivUp,
            "member wad factor div up"
        );
        assertEq(
            Wad.unwrap(TypedMath.wdivUp(Wad.wrap(wadDivUpDividend), WadFactor.wrap(denominator))),
            expectedWadDivUp,
            "typed wad factor div up"
        );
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
        this.wdivWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivDownWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivDownModWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivDownWadFactorByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivDownFactorByZero(WadFactor.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivDownModFactorByZero(WadFactor.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.rdivDownRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.rdivDownModRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.rdivRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.wdivUpWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.rdivUpRayByZero(Ray.wrap(1));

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

    function wdivWadByZero(Wad x) external pure returns (WadFactor) {
        return x.wdiv(Wad.wrap(0));
    }

    function wdivDownWadByZero(Wad x) external pure returns (WadFactor) {
        return x.wdivDown(Wad.wrap(0));
    }

    function wdivDownModWadByZero(Wad x) external pure returns (uint256) {
        return x.wdivDownMod(Wad.wrap(0));
    }

    function wdivDownWadFactorByZero(Wad x) external pure returns (Wad) {
        return x.wdivDown(WadFactor.wrap(0));
    }

    function wdivDownFactorByZero(WadFactor x) external pure returns (WadFactor) {
        return x.wdivDown(WadFactor.wrap(0));
    }

    function wdivDownModFactorByZero(WadFactor x) external pure returns (uint256) {
        return x.wdivDownMod(WadFactor.wrap(0));
    }

    function rdivDownRayByZero(Ray x) external pure returns (Ray) {
        return x / Ray.wrap(0);
    }

    function rdivDownModRayByZero(Ray x) external pure returns (uint256) {
        return x.rdivDownMod(Ray.wrap(0));
    }

    function rdivRayByZero(Ray x) external pure returns (Ray) {
        return x.rdiv(Ray.wrap(0));
    }

    function wdivUpWadByZero(Wad x) external pure returns (WadFactor) {
        return x.wdivUp(Wad.wrap(0));
    }

    function rdivUpRayByZero(Ray x) external pure returns (Ray) {
        return x.rdivUp(Ray.wrap(0));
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
