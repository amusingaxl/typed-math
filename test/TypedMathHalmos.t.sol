// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {RAY, Rad, Ray, TypedMath, WAD, Wad, WadFactor} from "../src/TypedMath.sol";

contract TypedMathHalmos {
    function check_wadFactorMulMatchesFormula(uint128 x, uint128 y) public pure {
        assert(WadFactor.unwrap(WadFactor.wrap(x) * WadFactor.wrap(y)) == (uint256(x) * uint256(y) + WAD / 2) / WAD);
        assert(WadFactor.unwrap(WadFactor.wrap(x).wmul(WadFactor.wrap(y))) == (uint256(x) * uint256(y) + WAD / 2) / WAD);
    }

    function check_wadFactorDivMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(
            WadFactor.unwrap(WadFactor.wrap(x) / WadFactor.wrap(y)) == (uint256(x) * WAD + uint256(y) / 2) / uint256(y)
        );
        assert(
            WadFactor.unwrap(WadFactor.wrap(x).wdiv(WadFactor.wrap(y)))
                == (uint256(x) * WAD + uint256(y) / 2) / uint256(y)
        );
    }

    function check_wadFactorDivUpMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(WadFactor.unwrap(WadFactor.wrap(x).wdivUp(WadFactor.wrap(y))) == _ceilDiv(uint256(x) * WAD, uint256(y)));
    }

    function check_wadFactorScalesWadMatchesFormula(uint128 x, uint128 factor) public pure {
        assert(Wad.unwrap(Wad.wrap(x).wmul(WadFactor.wrap(factor))) == (uint256(x) * uint256(factor) + WAD / 2) / WAD);
        assert(Wad.unwrap(WadFactor.wrap(factor).wmul(Wad.wrap(x))) == (uint256(x) * uint256(factor) + WAD / 2) / WAD);
    }

    function check_wadFactorDividesWadMatchesFormula(uint128 x, uint128 factor) public pure {
        if (factor == 0) return;
        assert(
            Wad.unwrap(Wad.wrap(x).wdiv(WadFactor.wrap(factor)))
                == (uint256(x) * WAD + uint256(factor) / 2) / uint256(factor)
        );
    }

    function check_wadRatioMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(WadFactor.unwrap(Wad.wrap(x).wdiv(Wad.wrap(y))) == (uint256(x) * WAD + uint256(y) / 2) / uint256(y));
    }

    function check_wadRatioDivUpMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(WadFactor.unwrap(Wad.wrap(x).wdivUp(Wad.wrap(y))) == _ceilDiv(uint256(x) * WAD, uint256(y)));
    }

    function check_rayMulMatchesFormula(uint128 x, uint128 y) public pure {
        assert(Ray.unwrap(Ray.wrap(x) * Ray.wrap(y)) == (uint256(x) * uint256(y) + RAY / 2) / RAY);
        assert(Ray.unwrap(Ray.wrap(x).rmul(Ray.wrap(y))) == (uint256(x) * uint256(y) + RAY / 2) / RAY);
    }

    function check_rayDivMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(Ray.unwrap(Ray.wrap(x) / Ray.wrap(y)) == (uint256(x) * RAY + uint256(y) / 2) / uint256(y));
        assert(Ray.unwrap(Ray.wrap(x).rdiv(Ray.wrap(y))) == (uint256(x) * RAY + uint256(y) / 2) / uint256(y));
    }

    function check_rayDivUpMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(Ray.unwrap(Ray.wrap(x).rdivUp(Ray.wrap(y))) == _ceilDiv(uint256(x) * RAY, uint256(y)));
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

    function check_rawUnsignedConversionsScale(uint32 raw) public pure {
        assert(Wad.unwrap(TypedMath.toWad(uint256(raw))) == uint256(raw) * 1e18);
        assert(Ray.unwrap(TypedMath.toRay(uint256(raw))) == uint256(raw) * 1e27);
        assert(Rad.unwrap(TypedMath.toRad(uint256(raw))) == uint256(raw) * 1e45);
    }

    function _ceilDiv(uint256 numerator, uint256 denominator) internal pure returns (uint256) {
        uint256 quotient = numerator / denominator;
        uint256 remainder = numerator % denominator;
        return remainder == 0 ? quotient : quotient + 1;
    }
}
