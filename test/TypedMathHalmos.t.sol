// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {RAY, Rad, Ray, SignedRad, SignedRay, SignedWad, TypedMath, WAD, Wad} from "../src/TypedMath.sol";

contract TypedMathHalmos {
    function check_wadMulMatchesFormula(uint128 x, uint128 y) public pure {
        assert(Wad.unwrap(Wad.wrap(x) * Wad.wrap(y)) == (uint256(x) * uint256(y) + WAD / 2) / WAD);
    }

    function check_wadDivMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(Wad.unwrap(Wad.wrap(x) / Wad.wrap(y)) == (uint256(x) * WAD + uint256(y) / 2) / uint256(y));
    }

    function check_rayMulMatchesFormula(uint128 x, uint128 y) public pure {
        assert(Ray.unwrap(Ray.wrap(x) * Ray.wrap(y)) == (uint256(x) * uint256(y) + RAY / 2) / RAY);
    }

    function check_rayDivMatchesFormula(uint128 x, uint128 y) public pure {
        if (y == 0) return;
        assert(Ray.unwrap(Ray.wrap(x) / Ray.wrap(y)) == (uint256(x) * RAY + uint256(y) / 2) / uint256(y));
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

    function check_unsignedCrossUnitMulMatchesRaw(uint32 wadRaw, uint32 rayRaw) public pure {
        Wad wad = Wad.wrap(wadRaw);
        Ray ray = Ray.wrap(rayRaw);
        Rad rad = wad.mul(ray);

        assert(Rad.unwrap(rad) == uint256(wadRaw) * uint256(rayRaw));
    }

    function check_rawUnsignedConversionsScale(uint32 raw) public pure {
        assert(Wad.unwrap(TypedMath.toWad(uint256(raw))) == uint256(raw) * 1e18);
        assert(Ray.unwrap(TypedMath.toRay(uint256(raw))) == uint256(raw) * 1e27);
        assert(Rad.unwrap(TypedMath.toRad(uint256(raw))) == uint256(raw) * 1e45);
    }

    function check_signedSameUnitAddSubRoundTrip(int96 x, int96 y) public pure {
        SignedWad wadX = SignedWad.wrap(x);
        SignedWad wadY = SignedWad.wrap(y);
        assert(SignedWad.unwrap((wadX + wadY) - wadY) == x);

        SignedRay rayX = SignedRay.wrap(x);
        SignedRay rayY = SignedRay.wrap(y);
        assert(SignedRay.unwrap((rayX + rayY) - rayY) == x);

        SignedRad radX = SignedRad.wrap(x);
        SignedRad radY = SignedRad.wrap(y);
        assert(SignedRad.unwrap((radX + radY) - radY) == x);
    }

    function check_signedCrossUnitMulMatchesRaw(int32 wadRaw, int32 rayRaw) public pure {
        SignedWad wad = SignedWad.wrap(wadRaw);
        SignedRay ray = SignedRay.wrap(rayRaw);
        SignedRad rad = wad.mul(ray);

        assert(SignedRad.unwrap(rad) == int256(wadRaw) * int256(rayRaw));
    }

    function check_rawSignedConversionsScale(int32 raw) public pure {
        assert(SignedWad.unwrap(TypedMath.toSignedWad(int256(raw))) == int256(raw) * 1e18);
        assert(SignedRay.unwrap(TypedMath.toSignedRay(int256(raw))) == int256(raw) * 1e27);
        assert(SignedRad.unwrap(TypedMath.toSignedRad(int256(raw))) == int256(raw) * 1e45);
    }
}
