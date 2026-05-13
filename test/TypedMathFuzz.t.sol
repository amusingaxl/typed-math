// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {
    Rad,
    DivisionByZero,
    PrecisionLoss,
    Ray,
    SignedRad,
    SignedRay,
    SignedWad,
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
    }

    function testFuzzRadSameUnitArithmetic(uint256 xRaw, uint256 yRaw) public pure {
        uint256 x = xRaw;
        uint256 yAdd = bound(yRaw, 0, type(uint256).max - x);
        uint256 ySub = bound(yRaw, 0, x);

        assertEq(Rad.unwrap(Rad.wrap(x).add(Rad.wrap(yAdd))), x + yAdd, "member rad add");
        assertEq(Rad.unwrap(TypedMath.add(Rad.wrap(x), Rad.wrap(yAdd))), x + yAdd, "typed rad add");
        assertEq(Rad.unwrap(Rad.wrap(x).sub(Rad.wrap(ySub))), x - ySub, "member rad sub");
        assertEq(Rad.unwrap(TypedMath.sub(Rad.wrap(x), Rad.wrap(ySub))), x - ySub, "typed rad sub");
    }

    function testFuzzUnsignedSameUnitAddSubFullDomain(uint256 xRaw, uint256 yRaw) public pure {
        uint256 x = xRaw;
        uint256 yAdd = bound(yRaw, 0, type(uint256).max - x);
        uint256 ySub = bound(yRaw, 0, x);

        assertEq(Wad.unwrap(Wad.wrap(x).add(Wad.wrap(yAdd))), x + yAdd, "member wad add");
        assertEq(Wad.unwrap(TypedMath.add(Wad.wrap(x), Wad.wrap(yAdd))), x + yAdd, "typed wad add");
        assertEq(Wad.unwrap(Wad.wrap(x).sub(Wad.wrap(ySub))), x - ySub, "member wad sub");
        assertEq(Wad.unwrap(TypedMath.sub(Wad.wrap(x), Wad.wrap(ySub))), x - ySub, "typed wad sub");

        assertEq(Ray.unwrap(Ray.wrap(x).add(Ray.wrap(yAdd))), x + yAdd, "member ray add");
        assertEq(Ray.unwrap(TypedMath.add(Ray.wrap(x), Ray.wrap(yAdd))), x + yAdd, "typed ray add");
        assertEq(Ray.unwrap(Ray.wrap(x).sub(Ray.wrap(ySub))), x - ySub, "member ray sub");
        assertEq(Ray.unwrap(TypedMath.sub(Ray.wrap(x), Ray.wrap(ySub))), x - ySub, "typed ray sub");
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

        uint256 wadDenominator = bound(wadRaw, 1, type(uint256).max);
        assertEq(Ray.unwrap(radValue.div(Wad.wrap(wadDenominator))), rad / wadDenominator, "member rad wad");
        assertEq(Ray.unwrap(TypedMath.div(radValue, Wad.wrap(wadDenominator))), rad / wadDenominator, "typed rad wad");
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

    function testFuzzSignedSameUnitArithmetic(int256 xRaw, int256 yRaw) public pure {
        int256 y = yRaw;
        int256 x = _boundSignedMulInput(xRaw, y);

        {
            SignedWad xWad = SignedWad.wrap(x);
            SignedWad yWad = SignedWad.wrap(y);
            int256 expectedWadMul = _roundDiv(x * y, int256(WAD));
            assertEq(SignedWad.unwrap(xWad * yWad), expectedWadMul, "operator signed wad mul");
            assertEq(SignedWad.unwrap(xWad.mul(yWad)), expectedWadMul, "member signed wad mul");
            assertEq(SignedWad.unwrap(TypedMath.mul(xWad, yWad)), expectedWadMul, "typed signed wad mul");
        }

        {
            SignedRay xRay = SignedRay.wrap(x);
            SignedRay yRay = SignedRay.wrap(y);
            int256 expectedRayMul = _roundDiv(x * y, int256(RAY));
            assertEq(SignedRay.unwrap(xRay * yRay), expectedRayMul, "operator signed ray mul");
            assertEq(SignedRay.unwrap(xRay.mul(yRay)), expectedRayMul, "member signed ray mul");
            assertEq(SignedRay.unwrap(TypedMath.mul(xRay, yRay)), expectedRayMul, "typed signed ray mul");
        }

        {
            int256 denominator = _nonZero(yRaw);
            int256 wadDividend = bound(xRaw, type(int256).min / int256(WAD), type(int256).max / int256(WAD));
            SignedWad dividendValue = SignedWad.wrap(wadDividend);
            SignedWad denominatorValue = SignedWad.wrap(denominator);
            int256 expectedDiv = _roundDiv(wadDividend * int256(WAD), denominator);
            assertEq(SignedWad.unwrap(dividendValue / denominatorValue), expectedDiv, "operator signed wad div");
            assertEq(SignedWad.unwrap(dividendValue.div(denominatorValue)), expectedDiv, "member signed wad div");
            assertEq(
                SignedWad.unwrap(TypedMath.div(dividendValue, denominatorValue)), expectedDiv, "typed signed wad div"
            );
        }

        {
            int256 denominator = _nonZero(yRaw);
            int256 rayDividend = bound(xRaw, type(int256).min / int256(RAY), type(int256).max / int256(RAY));
            SignedRay dividendValue = SignedRay.wrap(rayDividend);
            SignedRay denominatorValue = SignedRay.wrap(denominator);
            int256 expectedDiv = _roundDiv(rayDividend * int256(RAY), denominator);
            assertEq(SignedRay.unwrap(dividendValue / denominatorValue), expectedDiv, "operator signed ray div");
            assertEq(SignedRay.unwrap(dividendValue.div(denominatorValue)), expectedDiv, "member signed ray div");
            assertEq(
                SignedRay.unwrap(TypedMath.div(dividendValue, denominatorValue)), expectedDiv, "typed signed ray div"
            );
        }
    }

    function testFuzzSignedSameUnitAddSubFullDomain(int256 xRaw, int256 yRaw) public pure {
        int256 x = xRaw;
        int256 yAdd = bound(yRaw, _minAddend(x), _maxAddend(x));
        int256 ySub = bound(yRaw, _minSubtrahend(x), _maxSubtrahend(x));

        assertEq(SignedWad.unwrap(SignedWad.wrap(x).add(SignedWad.wrap(yAdd))), x + yAdd, "member signed wad add");
        assertEq(
            SignedWad.unwrap(TypedMath.add(SignedWad.wrap(x), SignedWad.wrap(yAdd))), x + yAdd, "typed signed wad add"
        );
        assertEq(SignedWad.unwrap(SignedWad.wrap(x).sub(SignedWad.wrap(ySub))), x - ySub, "member signed wad sub");
        assertEq(
            SignedWad.unwrap(TypedMath.sub(SignedWad.wrap(x), SignedWad.wrap(ySub))), x - ySub, "typed signed wad sub"
        );

        assertEq(SignedRay.unwrap(SignedRay.wrap(x).add(SignedRay.wrap(yAdd))), x + yAdd, "member signed ray add");
        assertEq(
            SignedRay.unwrap(TypedMath.add(SignedRay.wrap(x), SignedRay.wrap(yAdd))), x + yAdd, "typed signed ray add"
        );
        assertEq(SignedRay.unwrap(SignedRay.wrap(x).sub(SignedRay.wrap(ySub))), x - ySub, "member signed ray sub");
        assertEq(
            SignedRay.unwrap(TypedMath.sub(SignedRay.wrap(x), SignedRay.wrap(ySub))), x - ySub, "typed signed ray sub"
        );

        assertEq(SignedRad.unwrap(SignedRad.wrap(x).add(SignedRad.wrap(yAdd))), x + yAdd, "member signed rad add");
        assertEq(
            SignedRad.unwrap(TypedMath.add(SignedRad.wrap(x), SignedRad.wrap(yAdd))), x + yAdd, "typed signed rad add"
        );
        assertEq(SignedRad.unwrap(SignedRad.wrap(x).sub(SignedRad.wrap(ySub))), x - ySub, "member signed rad sub");
        assertEq(
            SignedRad.unwrap(TypedMath.sub(SignedRad.wrap(x), SignedRad.wrap(ySub))), x - ySub, "typed signed rad sub"
        );
    }

    function testFuzzSignedCrossUnitArithmetic(int256 wadRaw, int256 rayRaw, int256 radRaw) public pure {
        int256 ray = rayRaw;
        int256 wad = _boundSignedMulInput(wadRaw, ray);
        SignedWad wadValue = SignedWad.wrap(wad);
        SignedRay rayValue = SignedRay.wrap(ray);

        assertEq(SignedRad.unwrap(wadValue.mul(rayValue)), wad * ray, "member signed wad ray");
        assertEq(SignedRad.unwrap(TypedMath.mul(wadValue, rayValue)), wad * ray, "typed signed wad ray");
        assertEq(SignedRad.unwrap(rayValue.mul(wadValue)), ray * wad, "member signed ray wad");
        assertEq(SignedRad.unwrap(TypedMath.mul(rayValue, wadValue)), ray * wad, "typed signed ray wad");

        int256 rayDenominator = _nonZero(rayRaw);
        int256 rayDivRad = _boundSignedDivNumerator(radRaw, rayDenominator);
        SignedRad rayDivRadValue = SignedRad.wrap(rayDivRad);
        assertEq(
            SignedWad.unwrap(rayDivRadValue.div(SignedRay.wrap(rayDenominator))),
            rayDivRad / rayDenominator,
            "member signed rad ray"
        );
        assertEq(
            SignedWad.unwrap(TypedMath.div(rayDivRadValue, SignedRay.wrap(rayDenominator))),
            rayDivRad / rayDenominator,
            "typed signed rad ray"
        );

        int256 wadDenominator = _nonZero(wadRaw);
        int256 wadDivRad = _boundSignedDivNumerator(radRaw, wadDenominator);
        SignedRad wadDivRadValue = SignedRad.wrap(wadDivRad);
        assertEq(
            SignedRay.unwrap(wadDivRadValue.div(SignedWad.wrap(wadDenominator))),
            wadDivRad / wadDenominator,
            "member signed rad wad"
        );
        assertEq(
            SignedRay.unwrap(TypedMath.div(wadDivRadValue, SignedWad.wrap(wadDenominator))),
            wadDivRad / wadDenominator,
            "typed signed rad wad"
        );
    }

    function testFuzzSignedConversions(int256 valueRaw, int256 dustRaw) public pure {
        int256 value = bound(
            valueRaw,
            type(int256).min / int256(WAD_TO_RAD),
            (type(int256).max - int256(WAD_TO_RAD - 1)) / int256(WAD_TO_RAD)
        );
        int256 dust = dustRaw % int256(WAD_TO_RAY);

        SignedWad wad = SignedWad.wrap(value);
        SignedRay exactRay = SignedRay.wrap(value * int256(WAD_TO_RAY));
        SignedRad exactRad = SignedRad.wrap(value * int256(WAD_TO_RAD));
        SignedRay dustyRay = SignedRay.wrap(value * int256(WAD_TO_RAY) + dust);
        SignedRad dustyRad = SignedRad.wrap(value * int256(WAD_TO_RAD) + dust);

        assertEq(SignedRay.unwrap(TypedMath.toSignedRay(wad)), value * int256(WAD_TO_RAY), "signed wad to ray");
        assertEq(SignedRad.unwrap(TypedMath.toSignedRad(wad)), value * int256(WAD_TO_RAD), "signed wad to rad");
        assertEq(SignedWad.unwrap(TypedMath.toSignedWad(exactRay)), value, "signed ray to wad exact");
        assertEq(SignedWad.unwrap(TypedMath.toSignedWad(exactRad)), value, "signed rad to wad exact");
        assertEq(
            SignedRay.unwrap(TypedMath.toSignedRay(SignedRad.wrap(value * 1e18))), value, "signed rad to ray exact"
        );

        assertEq(
            SignedWad.unwrap(TypedMath.truncSignedWad(dustyRay)),
            (value * int256(WAD_TO_RAY) + dust) / int256(WAD_TO_RAY),
            "trunc signed ray to wad"
        );
        assertEq(
            SignedWad.unwrap(TypedMath.truncSignedWad(dustyRad)),
            (value * int256(WAD_TO_RAD) + dust) / int256(WAD_TO_RAD),
            "trunc signed rad to wad"
        );
        assertEq(
            SignedRay.unwrap(TypedMath.truncSignedRay(SignedRad.wrap(value * 1e18 + dust))),
            (value * 1e18 + dust) / 1e18,
            "trunc signed rad to ray"
        );
    }

    function testFuzzSignedExactConversionsRejectPrecisionLoss(int256 valueRaw, uint256 dustRaw) public {
        int256 value = bound(
            valueRaw,
            type(int256).min / int256(WAD_TO_RAD),
            (type(int256).max - int256(WAD_TO_RAD - 1)) / int256(WAD_TO_RAD)
        );
        int256 rayDust = int256(dustRaw % (WAD_TO_RAY - 1) + 1);
        int256 radRayDust = int256(dustRaw % (1e18 - 1) + 1);
        int256 radWadDust = int256(dustRaw % (WAD_TO_RAD - 1) + 1);

        vm.expectRevert(PrecisionLoss.selector);
        this.toSignedWadFromRay(SignedRay.wrap(value * int256(WAD_TO_RAY) + rayDust));

        vm.expectRevert(PrecisionLoss.selector);
        this.toSignedRayFromRad(SignedRad.wrap(value * 1e18 + radRayDust));

        vm.expectRevert(PrecisionLoss.selector);
        this.toSignedWadFromRad(SignedRad.wrap(value * int256(WAD_TO_RAD) + radWadDust));
    }

    function testFuzzSignedUnsignedRoundTrip(uint256 valueRaw) public pure {
        uint256 value = bound(valueRaw, 0, uint256(type(int256).max));

        Wad wad = Wad.wrap(value);
        Ray ray = Ray.wrap(value);
        Rad rad = Rad.wrap(value);

        assertEq(Wad.unwrap(TypedMath.toWad(TypedMath.toSignedWad(wad))), value, "wad signed round trip");
        assertEq(Ray.unwrap(TypedMath.toRay(TypedMath.toSignedRay(ray))), value, "ray signed round trip");
        assertEq(Rad.unwrap(TypedMath.toRad(TypedMath.toSignedRad(rad))), value, "rad signed round trip");
    }

    function testFuzzSignedComparisons(int256 xRaw, int256 yRaw) public pure {
        int256 x = xRaw;
        int256 y = yRaw;

        SignedWad xWad = SignedWad.wrap(x);
        SignedWad yWad = SignedWad.wrap(y);
        SignedRay xRay = SignedRay.wrap(x);
        SignedRay yRay = SignedRay.wrap(y);
        SignedRad xRad = SignedRad.wrap(x);
        SignedRad yRad = SignedRad.wrap(y);

        assertEq(xWad == yWad, x == y, "signed wad eq");
        assertEq(xWad != yWad, x != y, "signed wad neq");
        assertEq(xWad < yWad, x < y, "signed wad lt");
        assertEq(xWad <= yWad, x <= y, "signed wad lte");
        assertEq(xWad > yWad, x > y, "signed wad gt");
        assertEq(xWad >= yWad, x >= y, "signed wad gte");

        assertEq(xRay == yRay, x == y, "signed ray eq");
        assertEq(xRay != yRay, x != y, "signed ray neq");
        assertEq(xRay < yRay, x < y, "signed ray lt");
        assertEq(xRay <= yRay, x <= y, "signed ray lte");
        assertEq(xRay > yRay, x > y, "signed ray gt");
        assertEq(xRay >= yRay, x >= y, "signed ray gte");

        assertEq(xRad == yRad, x == y, "signed rad eq");
        assertEq(xRad != yRad, x != y, "signed rad neq");
        assertEq(xRad < yRad, x < y, "signed rad lt");
        assertEq(xRad <= yRad, x <= y, "signed rad lte");
        assertEq(xRad > yRad, x > y, "signed rad gt");
        assertEq(xRad >= yRad, x >= y, "signed rad gte");
    }

    function testDivisionByZeroReverts() public {
        vm.expectRevert(DivisionByZero.selector);
        this.divWadByZero(Wad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRayByZero(Ray.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRadByZeroRay(Rad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divRadByZeroWad(Rad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divSignedWadByZero(SignedWad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divSignedRayByZero(SignedRay.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divSignedRadByZeroRay(SignedRad.wrap(1));

        vm.expectRevert(DivisionByZero.selector);
        this.divSignedRadByZeroWad(SignedRad.wrap(1));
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

    function toSignedWadFromRay(SignedRay x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(x);
    }

    function toSignedRayFromRad(SignedRad x) external pure returns (SignedRay) {
        return TypedMath.toSignedRay(x);
    }

    function toSignedWadFromRad(SignedRad x) external pure returns (SignedWad) {
        return TypedMath.toSignedWad(x);
    }

    function divWadByZero(Wad x) external pure returns (Wad) {
        return x / Wad.wrap(0);
    }

    function divRayByZero(Ray x) external pure returns (Ray) {
        return x / Ray.wrap(0);
    }

    function divRadByZeroRay(Rad x) external pure returns (Wad) {
        return x.div(Ray.wrap(0));
    }

    function divRadByZeroWad(Rad x) external pure returns (Ray) {
        return x.div(Wad.wrap(0));
    }

    function divSignedWadByZero(SignedWad x) external pure returns (SignedWad) {
        return x / SignedWad.wrap(0);
    }

    function divSignedRayByZero(SignedRay x) external pure returns (SignedRay) {
        return x / SignedRay.wrap(0);
    }

    function divSignedRadByZeroRay(SignedRad x) external pure returns (SignedWad) {
        return x.div(SignedRay.wrap(0));
    }

    function divSignedRadByZeroWad(SignedRad x) external pure returns (SignedRay) {
        return x.div(SignedWad.wrap(0));
    }

    function _maxUnsignedMulInput(uint256 y, uint256 roundingBump) internal pure returns (uint256) {
        if (y == 0) return type(uint256).max;
        return (type(uint256).max - roundingBump) / y;
    }

    function _roundUnsignedMulDiv(uint256 x, uint256 y, uint256 scale) internal pure returns (uint256) {
        return (x * y + scale / 2) / scale;
    }

    function _nonZero(int256 x) internal pure returns (int256) {
        return x == 0 ? int256(1) : x;
    }

    function _boundSignedMulInput(int256 xRaw, int256 y) internal pure returns (int256) {
        if (y == 0 || y == 1) return xRaw;
        if (y == -1) return bound(xRaw, type(int256).min + 1, type(int256).max);

        int256 min = type(int256).min / y;
        int256 max = type(int256).max / y;
        if (min > max) (min, max) = (max, min);

        return bound(xRaw, min, max);
    }

    function _boundSignedDivNumerator(int256 numeratorRaw, int256 denominator) internal pure returns (int256) {
        if (denominator == -1) return bound(numeratorRaw, type(int256).min + 1, type(int256).max);
        return numeratorRaw;
    }

    function _minAddend(int256 x) internal pure returns (int256) {
        if (x > 0) return type(int256).min;
        return type(int256).min - x;
    }

    function _maxAddend(int256 x) internal pure returns (int256) {
        if (x > 0) return type(int256).max - x;
        return type(int256).max;
    }

    function _minSubtrahend(int256 x) internal pure returns (int256) {
        if (x < 0) return type(int256).min;
        return x - type(int256).max;
    }

    function _maxSubtrahend(int256 x) internal pure returns (int256) {
        if (x < 0) return x - type(int256).min;
        return type(int256).max;
    }

    function _roundDiv(int256 numerator, int256 denominator) internal pure returns (int256) {
        int256 quotient = numerator / denominator;
        int256 remainder = numerator % denominator;
        if (remainder == 0) return quotient;

        if (_abs(remainder) * 2 >= _abs(denominator)) {
            bool negative = (numerator < 0) != (denominator < 0);
            return negative ? quotient - 1 : quotient + 1;
        }

        return quotient;
    }

    function _abs(int256 x) internal pure returns (uint256) {
        return x < 0 ? uint256(-(x + 1)) + 1 : uint256(x);
    }
}
