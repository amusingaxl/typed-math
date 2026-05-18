// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

import {
    DivisionByZero,
    PrecisionLoss,
    RAY,
    Rad,
    Ray,
    TypedMath,
    WAD,
    WAD_TO_RAD,
    WAD_TO_RAY,
    Wad,
    WadFactor
} from "../src/TypedMath.sol";
import {RadDelta, RayDelta, TypedMathDelta, WadDelta} from "../src/TypedMathDelta.sol";

// Suite structure:
//
// - Formula checks use uint32 inputs. That keeps the decimal fixed-point
//   formulas inside a tractable non-overflowing domain while still proving
//   equivalence for arbitrary values in that domain.
// - Full-width and symbolic-boundary checks cover uint256 overflow,
//   underflow, division-by-zero, and conversion precision-loss behavior.
// - Run the full suite with the default Halmos panic policy. Then run the
//   `check_fullWidth*` and `check_symbolic*` subset with
//   `--panic-error-codes '*'` to make unexpected arithmetic panics fail.
//
// Applying strict arithmetic-panic checking to the full suite currently
// makes the uint32 formula proofs impractical because Halmos must also
// prove every intermediate decimal-scale checked operation non-overflowing.
contract TypedMathHalmos {
    uint256 private constant PANIC_ARITHMETIC = 0x11;

    function check_wadFactorMulMatchesFormula(uint32 x, uint32 y) public pure {
        uint256 expectedRound = _uncheckedRoundMul(uint256(x), uint256(y), WAD);
        uint256 expectedDown = uint256(x) * uint256(y) / WAD;
        assert(WadFactor.unwrap(WadFactor.wrap(x) * WadFactor.wrap(y)) == expectedDown);
        assert(WadFactor.unwrap(WadFactor.wrap(x).wmul(WadFactor.wrap(y))) == expectedRound);
        assert(WadFactor.unwrap(WadFactor.wrap(x).wmulDown(WadFactor.wrap(y))) == expectedDown);
    }

    function check_wadFactorDivMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        uint256 scaled = uint256(x) * WAD;
        uint256 expectedRound = _uncheckedRoundScaleDiv(uint256(x), WAD, uint256(y));
        uint256 expectedDown = scaled / uint256(y);
        assert(WadFactor.unwrap(WadFactor.wrap(x) / WadFactor.wrap(y)) == expectedDown);
        assert(WadFactor.unwrap(WadFactor.wrap(x).wdiv(WadFactor.wrap(y))) == expectedRound);
        assert(WadFactor.unwrap(WadFactor.wrap(x).wdivDown(WadFactor.wrap(y))) == expectedDown);
    }

    function check_wadFactorDivUpMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        assert(
            WadFactor.unwrap(WadFactor.wrap(x).wdivUp(WadFactor.wrap(y)))
                == _uncheckedCeilScaleDiv(uint256(x), WAD, uint256(y))
        );
    }

    function check_wadFactorScalesWadMatchesFormula(uint32 x, uint32 factor) public pure {
        uint256 expected = _uncheckedRoundMul(uint256(x), uint256(factor), WAD);
        uint256 expectedDown = uint256(x) * uint256(factor) / WAD;
        assert(Wad.unwrap(Wad.wrap(x).wmul(WadFactor.wrap(factor))) == expected);
        assert(Wad.unwrap(WadFactor.wrap(factor).wmul(Wad.wrap(x))) == expected);
        assert(Wad.unwrap(Wad.wrap(x).wmulDown(WadFactor.wrap(factor))) == expectedDown);
        assert(Wad.unwrap(WadFactor.wrap(factor).wmulDown(Wad.wrap(x))) == expectedDown);
    }

    function check_wadFactorDividesWadMatchesFormula(uint32 x, uint32 factor) public pure {
        if (factor == 0) return;
        uint256 scaled = uint256(x) * WAD;
        assert(
            Wad.unwrap(Wad.wrap(x).wdiv(WadFactor.wrap(factor)))
                == _uncheckedRoundScaleDiv(uint256(x), WAD, uint256(factor))
        );
        assert(Wad.unwrap(Wad.wrap(x).wdivDown(WadFactor.wrap(factor))) == scaled / uint256(factor));
    }

    function check_wadRatioMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        uint256 scaled = uint256(x) * WAD;
        uint256 expectedDown = scaled / uint256(y);
        assert(WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(y))) == _uncheckedRoundScaleDiv(uint256(x), WAD, uint256(y)));
        assert(WadFactor.unwrap(Wad.wrap(x).wdivDown(Wad.wrap(y))) == expectedDown);
    }

    function check_wadRatioDivUpMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        assert(WadFactor.unwrap(Wad.wrap(x).wdivUp(Wad.wrap(y))) == _uncheckedCeilScaleDiv(uint256(x), WAD, uint256(y)));
    }

    function check_rayMulMatchesFormula(uint32 x, uint32 y) public pure {
        uint256 expectedRound = _uncheckedRoundMul(uint256(x), uint256(y), RAY);
        uint256 expectedDown = uint256(x) * uint256(y) / RAY;
        assert(Ray.unwrap(Ray.wrap(x) * Ray.wrap(y)) == expectedDown);
        assert(Ray.unwrap(Ray.wrap(x).rmul(Ray.wrap(y))) == expectedRound);
        assert(Ray.unwrap(Ray.wrap(x).rmulDown(Ray.wrap(y))) == expectedDown);
    }

    function check_rayDivMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        uint256 scaled = uint256(x) * RAY;
        uint256 expectedRound = _uncheckedRoundScaleDiv(uint256(x), RAY, uint256(y));
        uint256 expectedDown = scaled / uint256(y);
        assert(Ray.unwrap(Ray.wrap(x) / Ray.wrap(y)) == expectedDown);
        assert(Ray.unwrap(Ray.wrap(x).rdiv(Ray.wrap(y))) == expectedRound);
        assert(Ray.unwrap(Ray.wrap(x).rdivDown(Ray.wrap(y))) == expectedDown);
    }

    function check_wadFactorDivDownModReconstructs() public pure {
        uint256 x = 11;
        uint256 y = 3;
        uint256 scaled = x * WAD;
        uint256 quotient = WadFactor.unwrap(WadFactor.wrap(x).wdivDown(WadFactor.wrap(y)));
        uint256 remainder = WadFactor.wrap(x).wdivDownMod(WadFactor.wrap(y));
        assert(remainder == scaled % y);
        assert(scaled == y * quotient + remainder);
        assert(remainder < y);
    }

    function check_wadRatioDivDownModReconstructs() public pure {
        uint256 x = 13;
        uint256 y = 5;
        uint256 scaled = x * WAD;
        uint256 quotient = WadFactor.unwrap(Wad.wrap(x).wdivDown(Wad.wrap(y)));
        uint256 remainder = Wad.wrap(x).wdivDownMod(Wad.wrap(y));
        assert(remainder == scaled % y);
        assert(scaled == y * quotient + remainder);
        assert(remainder < y);
    }

    function check_rayDivDownModReconstructs() public pure {
        uint256 x = 17;
        uint256 y = 7;
        uint256 scaled = x * RAY;
        uint256 quotient = Ray.unwrap(Ray.wrap(x).rdivDown(Ray.wrap(y)));
        uint256 remainder = Ray.wrap(x).rdivDownMod(Ray.wrap(y));
        assert(remainder == scaled % y);
        assert(scaled == y * quotient + remainder);
        assert(remainder < y);
    }

    function check_rayDivUpMatchesFormula(uint32 x, uint32 y) public pure {
        if (y == 0) return;
        assert(Ray.unwrap(Ray.wrap(x).rdivUp(Ray.wrap(y))) == _uncheckedCeilScaleDiv(uint256(x), RAY, uint256(y)));
    }

    function check_unsignedSameUnitAddSubRoundTrip(uint128 x, uint128 y) public pure {
        Wad wadX = Wad.wrap(x);
        Wad wadY = Wad.wrap(y);
        assert(Wad.unwrap((wadX + wadY) - wadY) == x);

        Ray rayX = Ray.wrap(x);
        Ray rayY = Ray.wrap(y);
        assert(Ray.unwrap((rayX + rayY) - rayY) == x);

        Rad radX = Rad.wrap(x);
        Rad radY = Rad.wrap(y);
        assert(Rad.unwrap((radX + radY) - radY) == x);
    }

    function check_unsignedComparisonsMatchRawValues(uint128 x, uint128 y) public pure {
        Wad wadX = Wad.wrap(x);
        Wad wadY = Wad.wrap(y);
        assert((wadX < wadY) == (x < y));
        assert((wadX <= wadY) == (x <= y));
        assert((wadX > wadY) == (x > y));
        assert((wadX >= wadY) == (x >= y));
        assert((wadX == wadY) == (x == y));
        assert((wadX != wadY) == (x != y));
    }

    function check_unsignedMinMaxMatchRawValues(uint128 x, uint128 y) public pure {
        Wad wadX = Wad.wrap(x);
        Wad wadY = Wad.wrap(y);
        assert(Wad.unwrap(wadX.min(wadY)) == (x <= y ? x : y));
        assert(Wad.unwrap(wadX.max(wadY)) == (x >= y ? x : y));

        Ray rayX = Ray.wrap(x);
        Ray rayY = Ray.wrap(y);
        assert(Ray.unwrap(rayX.min(rayY)) == (x <= y ? x : y));
        assert(Ray.unwrap(rayX.max(rayY)) == (x >= y ? x : y));

        Rad radX = Rad.wrap(x);
        Rad radY = Rad.wrap(y);
        assert(Rad.unwrap(radX.min(radY)) == (x <= y ? x : y));
        assert(Rad.unwrap(radX.max(radY)) == (x >= y ? x : y));
    }

    function check_unsignedCrossUnitMulMatchesRaw(uint32 wadRaw, uint32 rayRaw) public pure {
        Wad wad = Wad.wrap(wadRaw);
        Ray ray = Ray.wrap(rayRaw);
        Rad rad = wad.mul(ray);

        assert(Rad.unwrap(rad) == uint256(wadRaw) * uint256(rayRaw));
    }

    function check_unsignedCrossUnitDivUpMatchesFormula(uint128 radRaw, uint128 denominatorRaw) public pure {
        if (denominatorRaw == 0) return;

        Rad rad = Rad.wrap(radRaw);
        Ray ray = Ray.wrap(denominatorRaw);
        Wad wad = Wad.wrap(denominatorRaw);

        assert(Wad.unwrap(rad.divUp(ray)) == _ceilDiv(uint256(radRaw), uint256(denominatorRaw)));
        assert(Ray.unwrap(rad.divUp(wad)) == _ceilDiv(uint256(radRaw), uint256(denominatorRaw)));
    }

    function check_rawUnsignedConversionsScale() public pure {
        uint256 raw = 42;

        assert(Wad.unwrap(TypedMath.toWad(raw)) == raw * WAD);
        assert(Ray.unwrap(TypedMath.toRay(raw)) == raw * RAY);
        assert(Rad.unwrap(TypedMath.toRad(raw)) == raw * (10 ** 45));
    }

    function check_deltaWadAddMatchesFormula(uint128 x, int64 delta) public pure {
        if (delta >= 0) {
            assert(Wad.unwrap(TypedMathDelta.add(Wad.wrap(x), WadDelta.wrap(delta))) == uint256(x) + uint64(delta));
            return;
        }

        uint256 magnitude = _magnitude(delta);
        if (uint256(x) < magnitude) return;

        assert(Wad.unwrap(TypedMathDelta.add(Wad.wrap(x), WadDelta.wrap(delta))) == uint256(x) - magnitude);
    }

    function check_deltaRadSubMatchesFormula(uint128 x, int64 delta) public pure {
        if (delta >= 0) {
            if (uint256(x) < uint64(delta)) return;
            assert(Rad.unwrap(TypedMathDelta.sub(Rad.wrap(x), RadDelta.wrap(delta))) == uint256(x) - uint64(delta));
            return;
        }

        uint256 magnitude = _magnitude(delta);
        assert(Rad.unwrap(TypedMathDelta.sub(Rad.wrap(x), RadDelta.wrap(delta))) == uint256(x) + magnitude);
    }

    function check_deltaMulMatchesFormula(uint32 x, int32 delta) public pure {
        int256 expected = int256(uint256(x)) * int256(delta);

        assert(RadDelta.unwrap(TypedMathDelta.mul(Ray.wrap(x), WadDelta.wrap(delta))) == expected);
        assert(RadDelta.unwrap(TypedMathDelta.mul(Wad.wrap(x), RayDelta.wrap(delta))) == expected);
    }

    function check_fullWidthSameUnitAddSubOverflow(uint256 x, uint256 y) public view {
        _assertAddEnvelope(this.wadAdd, x, y);
        _assertAddEnvelope(this.wadFactorAdd, x, y);
        _assertAddEnvelope(this.rayAdd, x, y);
        _assertAddEnvelope(this.radAdd, x, y);

        _assertSubEnvelope(this.wadSub, x, y);
        _assertSubEnvelope(this.wadFactorSub, x, y);
        _assertSubEnvelope(this.raySub, x, y);
        _assertSubEnvelope(this.radSub, x, y);
    }

    function check_fullWidthComparisonsMatchRawValues(uint256 x, uint256 y) public pure {
        Wad wadX = Wad.wrap(x);
        Wad wadY = Wad.wrap(y);
        assert((wadX < wadY) == (x < y));
        assert((wadX <= wadY) == (x <= y));
        assert((wadX > wadY) == (x > y));
        assert((wadX >= wadY) == (x >= y));
        assert((wadX == wadY) == (x == y));
        assert((wadX != wadY) == (x != y));
        assert(Wad.unwrap(wadX.min(wadY)) == (x <= y ? x : y));
        assert(Wad.unwrap(wadX.max(wadY)) == (x >= y ? x : y));

        WadFactor factorX = WadFactor.wrap(x);
        WadFactor factorY = WadFactor.wrap(y);
        assert((factorX < factorY) == (x < y));
        assert((factorX <= factorY) == (x <= y));
        assert((factorX > factorY) == (x > y));
        assert((factorX >= factorY) == (x >= y));
        assert((factorX == factorY) == (x == y));
        assert((factorX != factorY) == (x != y));
        assert(WadFactor.unwrap(factorX.min(factorY)) == (x <= y ? x : y));
        assert(WadFactor.unwrap(factorX.max(factorY)) == (x >= y ? x : y));
    }

    function check_symbolicWmulRoundingOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max - WAD / 2 + uint256(delta);
        _assertRoundMulEnvelope(this.wadFactorWmul, x, 1, WAD / 2);
        _assertRoundMulEnvelope(this.wadAmountWmul, x, 1, WAD / 2);
        _assertRoundMulEnvelope(this.wadFactorAmountWmul, x, 1, WAD / 2);
    }

    function check_symbolicWmulProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / 2 + uint256(delta);
        _assertRoundMulEnvelope(this.wadFactorWmul, x, 2, WAD / 2);
        _assertRoundMulEnvelope(this.wadAmountWmul, x, 2, WAD / 2);
        _assertRoundMulEnvelope(this.wadFactorAmountWmul, x, 2, WAD / 2);
        _assertDownMulEnvelope(this.wadFactorWmulDown, x, 2, WAD);
        _assertDownMulEnvelope(this.wadAmountWmulDown, x, 2, WAD);
        _assertDownMulEnvelope(this.wadFactorAmountWmulDown, x, 2, WAD);
    }

    function check_symbolicRmulRoundingOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max - RAY / 2 + uint256(delta);
        _assertRoundMulEnvelope(this.rayRmul, x, 1, RAY / 2);
    }

    function check_symbolicRmulProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / 2 + uint256(delta);
        _assertRoundMulEnvelope(this.rayRmul, x, 2, RAY / 2);
        _assertDownMulEnvelope(this.rayRmulDown, x, 2, RAY);
    }

    function check_symbolicWdivProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / WAD + uint256(delta);
        _assertRoundDivEnvelope(this.wadFactorWdiv, x, 1, WAD);
        _assertRoundDivEnvelope(this.wadRatioWdiv, x, 1, WAD);
        _assertRoundDivEnvelope(this.wadAmountWdiv, x, 1, WAD);
        _assertDownDivEnvelope(this.wadFactorWdivDown, x, 1, WAD);
        _assertDownDivEnvelope(this.wadRatioWdivDown, x, 1, WAD);
        _assertDownDivEnvelope(this.wadAmountWdivDown, x, 1, WAD);
        _assertModEnvelope(this.wadFactorWdivDownMod, x, 1, WAD);
        _assertModEnvelope(this.wadRatioWdivDownMod, x, 1, WAD);
    }

    function check_symbolicWdivRoundingOverflowBoundary(uint8 delta) public view {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / WAD + uint256(delta);
        _assertRoundDivEnvelope(this.wadFactorWdiv, x, y, WAD);
        _assertRoundDivEnvelope(this.wadRatioWdiv, x, y, WAD);
        _assertRoundDivEnvelope(this.wadAmountWdiv, x, y, WAD);
    }

    function check_symbolicRdivProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / RAY + uint256(delta);
        _assertRoundDivEnvelope(this.rayRdiv, x, 1, RAY);
        _assertDownDivEnvelope(this.rayRdivDown, x, 1, RAY);
        _assertModEnvelope(this.rayRdivDownMod, x, 1, RAY);
    }

    function check_symbolicRdivRoundingOverflowBoundary(uint8 delta) public view {
        uint256 y = type(uint256).max;
        uint256 x = (type(uint256).max - y / 2) / RAY + uint256(delta);
        _assertRoundDivEnvelope(this.rayRdiv, x, y, RAY);
    }

    function check_symbolicWdivUpProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / WAD + uint256(delta);
        _assertCeilScaleDivEnvelope(this.wadFactorWdivUp, x, 1, WAD);
        _assertCeilScaleDivEnvelope(this.wadRatioWdivUp, x, 1, WAD);
        _assertCeilScaleDivEnvelope(this.wadAmountWdivUp, x, 1, WAD);
    }

    function check_symbolicRdivUpProductOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / RAY + uint256(delta);
        _assertCeilScaleDivEnvelope(this.rayRdivUp, x, 1, RAY);
    }

    function check_symbolicCrossUnitMulOverflowBoundary(uint8 delta) public view {
        uint256 wadRaw = type(uint256).max / 2 + uint256(delta);
        uint256 rayRaw = 2;
        bool succeeds = _mulSafe(wadRaw, rayRaw);

        try this.wadRayMul(wadRaw, rayRaw) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }

        try this.rayWadMul(rayRaw, wadRaw) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function check_fullWidthCrossUnitDivZero(uint256 radRaw, uint256 denominatorRaw) public view {
        _assertRawDivEnvelope(this.radDivRay, radRaw, denominatorRaw);
        _assertRawDivEnvelope(this.radDivWad, radRaw, denominatorRaw);
        _assertRawDivUpEnvelope(this.radDivUpRay, radRaw, denominatorRaw);
        _assertRawDivUpEnvelope(this.radDivUpWad, radRaw, denominatorRaw);
    }

    function check_symbolicRawToWadConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / WAD + uint256(delta);
        _assertScaleConversionEnvelope(this.rawToWad, x, WAD);
    }

    function check_symbolicRawToRayConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / RAY + uint256(delta);
        _assertScaleConversionEnvelope(this.rawToRay, x, RAY);
    }

    function check_symbolicRawToRadConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / 10 ** 45 + uint256(delta);
        _assertScaleConversionEnvelope(this.rawToRad, x, 10 ** 45);
    }

    function check_symbolicWadToRayConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / WAD_TO_RAY + uint256(delta);
        _assertScaleConversionEnvelope(this.wadToRay, x, WAD_TO_RAY);
    }

    function check_symbolicWadToRadConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / WAD_TO_RAD + uint256(delta);
        _assertScaleConversionEnvelope(this.wadToRad, x, WAD_TO_RAD);
    }

    function check_symbolicRayToRadConversionOverflowBoundary(uint8 delta) public view {
        uint256 x = type(uint256).max / 10 ** 18 + uint256(delta);
        _assertScaleConversionEnvelope(this.rayToRad, x, 10 ** 18);
    }

    function check_fullWidthRayToWadConversionPrecisionLoss(uint256 x) public view {
        _assertExactNarrowingEnvelope(this.rayToWad, x, WAD_TO_RAY);
    }

    function check_fullWidthRadToWadConversionPrecisionLoss(uint256 x) public view {
        _assertExactNarrowingEnvelope(this.radToWad, x, WAD_TO_RAD);
    }

    function check_fullWidthRadToRayConversionPrecisionLoss(uint256 x) public view {
        _assertExactNarrowingEnvelope(this.radToRay, x, 10 ** 18);
    }

    function wadAdd(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x) + Wad.wrap(y));
    }

    function wadFactorAdd(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x) + WadFactor.wrap(y));
    }

    function rayAdd(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x) + Ray.wrap(y));
    }

    function radAdd(uint256 x, uint256 y) external pure returns (uint256) {
        return Rad.unwrap(Rad.wrap(x) + Rad.wrap(y));
    }

    function wadSub(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x) - Wad.wrap(y));
    }

    function wadFactorSub(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x) - WadFactor.wrap(y));
    }

    function raySub(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x) - Ray.wrap(y));
    }

    function radSub(uint256 x, uint256 y) external pure returns (uint256) {
        return Rad.unwrap(Rad.wrap(x) - Rad.wrap(y));
    }

    function wadFactorWmul(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x).wmul(WadFactor.wrap(y)));
    }

    function wadFactorWmulDown(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x).wmulDown(WadFactor.wrap(y)));
    }

    function wadAmountWmul(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x).wmul(WadFactor.wrap(y)));
    }

    function wadFactorAmountWmul(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(WadFactor.wrap(x).wmul(Wad.wrap(y)));
    }

    function wadAmountWmulDown(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x).wmulDown(WadFactor.wrap(y)));
    }

    function wadFactorAmountWmulDown(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(WadFactor.wrap(x).wmulDown(Wad.wrap(y)));
    }

    function rayRmul(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x).rmul(Ray.wrap(y)));
    }

    function rayRmulDown(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x).rmulDown(Ray.wrap(y)));
    }

    function wadFactorWdiv(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x).wdiv(WadFactor.wrap(y)));
    }

    function wadRatioWdiv(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(y)));
    }

    function wadAmountWdiv(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x).wdiv(WadFactor.wrap(y)));
    }

    function rayRdiv(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x).rdiv(Ray.wrap(y)));
    }

    function wadFactorWdivDown(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x).wdivDown(WadFactor.wrap(y)));
    }

    function wadRatioWdivDown(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(Wad.wrap(x).wdivDown(Wad.wrap(y)));
    }

    function wadAmountWdivDown(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x).wdivDown(WadFactor.wrap(y)));
    }

    function rayRdivDown(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x).rdivDown(Ray.wrap(y)));
    }

    function wadFactorWdivDownMod(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.wrap(x).wdivDownMod(WadFactor.wrap(y));
    }

    function wadRatioWdivDownMod(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.wrap(x).wdivDownMod(Wad.wrap(y));
    }

    function rayRdivDownMod(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.wrap(x).rdivDownMod(Ray.wrap(y));
    }

    function wadFactorWdivUp(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(WadFactor.wrap(x).wdivUp(WadFactor.wrap(y)));
    }

    function wadRatioWdivUp(uint256 x, uint256 y) external pure returns (uint256) {
        return WadFactor.unwrap(Wad.wrap(x).wdivUp(Wad.wrap(y)));
    }

    function wadAmountWdivUp(uint256 x, uint256 y) external pure returns (uint256) {
        return Wad.unwrap(Wad.wrap(x).wdivUp(WadFactor.wrap(y)));
    }

    function rayRdivUp(uint256 x, uint256 y) external pure returns (uint256) {
        return Ray.unwrap(Ray.wrap(x).rdivUp(Ray.wrap(y)));
    }

    function wadRayMul(uint256 wadRaw, uint256 rayRaw) external pure returns (uint256) {
        return Rad.unwrap(Wad.wrap(wadRaw).mul(Ray.wrap(rayRaw)));
    }

    function rayWadMul(uint256 rayRaw, uint256 wadRaw) external pure returns (uint256) {
        return Rad.unwrap(Ray.wrap(rayRaw).mul(Wad.wrap(wadRaw)));
    }

    function radDivRay(uint256 radRaw, uint256 rayRaw) external pure returns (uint256) {
        return Wad.unwrap(Rad.wrap(radRaw).div(Ray.wrap(rayRaw)));
    }

    function radDivWad(uint256 radRaw, uint256 wadRaw) external pure returns (uint256) {
        return Ray.unwrap(Rad.wrap(radRaw).div(Wad.wrap(wadRaw)));
    }

    function radDivUpRay(uint256 radRaw, uint256 rayRaw) external pure returns (uint256) {
        return Wad.unwrap(Rad.wrap(radRaw).divUp(Ray.wrap(rayRaw)));
    }

    function radDivUpWad(uint256 radRaw, uint256 wadRaw) external pure returns (uint256) {
        return Ray.unwrap(Rad.wrap(radRaw).divUp(Wad.wrap(wadRaw)));
    }

    function rawToWad(uint256 x) external pure returns (uint256) {
        return Wad.unwrap(TypedMath.toWad(x));
    }

    function rawToRay(uint256 x) external pure returns (uint256) {
        return Ray.unwrap(TypedMath.toRay(x));
    }

    function rawToRad(uint256 x) external pure returns (uint256) {
        return Rad.unwrap(TypedMath.toRad(x));
    }

    function wadToRay(uint256 x) external pure returns (uint256) {
        return Ray.unwrap(TypedMath.toRay(Wad.wrap(x)));
    }

    function wadToRad(uint256 x) external pure returns (uint256) {
        return Rad.unwrap(TypedMath.toRad(Wad.wrap(x)));
    }

    function rayToRad(uint256 x) external pure returns (uint256) {
        return Rad.unwrap(TypedMath.toRad(Ray.wrap(x)));
    }

    function rayToWad(uint256 x) external pure returns (uint256) {
        return Wad.unwrap(TypedMath.toWad(Ray.wrap(x)));
    }

    function radToWad(uint256 x) external pure returns (uint256) {
        return Wad.unwrap(TypedMath.toWad(Rad.wrap(x)));
    }

    function radToRay(uint256 x) external pure returns (uint256) {
        return Ray.unwrap(TypedMath.toRay(Rad.wrap(x)));
    }

    function _assertAddEnvelope(function(uint256, uint256) external pure returns (uint256) op, uint256 x, uint256 y)
        internal
        pure
    {
        bool succeeds = x <= type(uint256).max - y;

        try op(x, y) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function _assertSubEnvelope(function(uint256, uint256) external pure returns (uint256) op, uint256 x, uint256 y)
        internal
        pure
    {
        bool succeeds = x >= y;

        try op(x, y) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function _assertRoundMulEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 bump
    ) internal pure {
        bool succeeds = _mulAddSafe(x, y, bump);

        try op(x, y) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function _assertDownMulEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 scale
    ) internal pure {
        bool succeeds = _mulSafe(x, y);

        try op(x, y) returns (uint256 actual) {
            assert(succeeds);
            assert(actual == x * y / scale);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function _assertRoundDivEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 scale
    ) internal pure {
        bool productSafe = _mulSafe(x, scale);
        bool succeeds = productSafe && y != 0 && x * scale <= type(uint256).max - y / 2;

        try op(x, y) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(productSafe && y != 0 && !succeeds || !productSafe);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            assert(productSafe && y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertDownDivEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 scale
    ) internal pure {
        bool productSafe = _mulSafe(x, scale);
        bool succeeds = productSafe && y != 0;

        try op(x, y) returns (uint256 actual) {
            assert(succeeds);
            assert(actual == x * scale / y);
        } catch Panic(uint256 code) {
            assert(!productSafe);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            assert(productSafe && y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertModEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 scale
    ) internal pure {
        bool productSafe = _mulSafe(x, scale);
        bool succeeds = productSafe && y != 0;

        try op(x, y) returns (uint256 actual) {
            assert(succeeds);
            uint256 numerator = x * scale;
            uint256 quotient = numerator / y;
            assert(actual == numerator % y);
            assert(numerator == y * quotient + actual);
            assert(actual < y);
        } catch Panic(uint256 code) {
            assert(!productSafe);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            assert(productSafe && y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertCeilScaleDivEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y,
        uint256 scale
    ) internal pure {
        bool productSafe = _mulSafe(x, scale);
        bool succeeds = productSafe && y != 0;

        try op(x, y) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!productSafe);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            assert(productSafe && y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertRawDivEnvelope(function(uint256, uint256) external pure returns (uint256) op, uint256 x, uint256 y)
        internal
        pure
    {
        try op(x, y) returns (uint256 actual) {
            assert(y != 0);
            assert(actual == x / y);
        } catch (bytes memory reason) {
            assert(y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertRawDivUpEnvelope(
        function(uint256, uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 y
    ) internal pure {
        try op(x, y) returns (uint256 actual) {
            assert(y != 0);
            assert(actual == _ceilDiv(x, y));
        } catch (bytes memory reason) {
            assert(y == 0);
            _assertDivisionByZero(reason);
        }
    }

    function _assertScaleConversionEnvelope(
        function(uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 scale
    ) internal pure {
        bool succeeds = _mulSafe(x, scale);

        try op(x) returns (uint256) {
            assert(succeeds);
        } catch Panic(uint256 code) {
            assert(!succeeds);
            _assertArithmeticPanic(code);
        } catch (bytes memory reason) {
            _assertNoCustomRevert(reason);
        }
    }

    function _assertExactNarrowingEnvelope(
        function(uint256) external pure returns (uint256) op,
        uint256 x,
        uint256 scale
    ) internal pure {
        bool succeeds = x % scale == 0;

        try op(x) returns (uint256 actual) {
            assert(succeeds);
            assert(actual == x / scale);
        } catch (bytes memory reason) {
            assert(!succeeds);
            _assertPrecisionLoss(reason);
        }
    }

    function _mulSafe(uint256 x, uint256 y) internal pure returns (bool) {
        return y == 0 || x <= type(uint256).max / y;
    }

    function _mulAddSafe(uint256 x, uint256 y, uint256 bump) internal pure returns (bool) {
        return y == 0 || x <= (type(uint256).max - bump) / y;
    }

    function _ceilDiv(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }

    function _magnitude(int256 x) internal pure returns (uint256) {
        return x >= 0 ? uint256(x) : uint256(-(x + 1)) + 1;
    }

    function _uncheckedRoundMul(uint256 x, uint256 y, uint256 scale) internal pure returns (uint256 result) {
        unchecked {
            result = (x * y + scale / 2) / scale;
        }
    }

    function _uncheckedRoundScaleDiv(uint256 x, uint256 scale, uint256 denominator)
        internal
        pure
        returns (uint256 result)
    {
        unchecked {
            result = (x * scale + denominator / 2) / denominator;
        }
    }

    function _uncheckedCeilScaleDiv(uint256 x, uint256 scale, uint256 denominator)
        internal
        pure
        returns (uint256 result)
    {
        unchecked {
            uint256 numerator = x * scale;
            uint256 quotient = numerator / denominator;
            uint256 remainder = numerator % denominator;
            result = remainder == 0 ? quotient : quotient + 1;
        }
    }

    function _assertArithmeticPanic(uint256 code) internal pure {
        assert(code == PANIC_ARITHMETIC);
    }

    function _assertDivisionByZero(bytes memory reason) internal pure {
        assert(_selector(reason) == DivisionByZero.selector);
    }

    function _assertPrecisionLoss(bytes memory reason) internal pure {
        assert(_selector(reason) == PrecisionLoss.selector);
    }

    function _assertNoCustomRevert(bytes memory reason) internal pure {
        reason;
        assert(false);
    }

    function _selector(bytes memory reason) internal pure returns (bytes4 selector) {
        if (reason.length < 4) return bytes4(0);

        assembly {
            selector := mload(add(reason, 32))
        }
    }
}
