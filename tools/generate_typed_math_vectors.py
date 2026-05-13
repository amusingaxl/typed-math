#!/usr/bin/env python3
import argparse
import json
import random

WAD = 10**18
RAY = 10**27
RAD = 10**45
UINT256_MAX = 2**256 - 1
INT256_MAX = 2**255 - 1
INT256_MIN = -(2**255)
WAD_TO_RAY = 10**9
RAY_TO_RAD = 10**18
WAD_TO_RAD = 10**27


def unsigned_mul(x, y, scale):
    return (x * y + scale // 2) // scale


def unsigned_div(x, y, scale):
    return (x * scale + y // 2) // y


def signed_round_div(numerator, denominator):
    sign = -1 if (numerator < 0) ^ (denominator < 0) else 1
    quotient, remainder = divmod(abs(numerator), abs(denominator))
    if remainder * 2 >= abs(denominator):
        quotient += 1
    return sign * quotient


def signed_mul(x, y, scale):
    return signed_round_div(x * y, scale)


def signed_div(x, y, scale):
    return signed_round_div(x * scale, y)


def signed_trunc_div(x, y):
    sign = -1 if (x < 0) ^ (y < 0) else 1
    return sign * (abs(x) // abs(y))


def rand_uint(rng, max_value, scale):
    interesting = [
        0,
        1,
        scale // 2 - 1,
        scale // 2,
        scale // 2 + 1,
        scale - 1,
        scale,
        scale + 1,
        2 * scale,
        10 * scale,
        max_value,
    ]
    candidates = [value for value in interesting if 0 <= value <= max_value]
    if candidates and rng.randrange(4) == 0:
        return rng.choice(candidates)

    bits = max(1, max_value.bit_length())
    return rng.getrandbits(bits) % (max_value + 1)


def rand_nonzero_uint(rng, max_value, scale):
    value = rand_uint(rng, max_value, scale)
    if value == 0:
        return 1
    return value


def rand_signed(rng, max_abs, scale):
    value = rand_uint(rng, max_abs, scale)
    if value != 0 and rng.getrandbits(1) == 1:
        return -value
    return value


def rand_nonzero_signed(rng, max_abs, scale):
    value = rand_signed(rng, max_abs, scale)
    if value == 0:
        return -1 if rng.getrandbits(1) == 1 else 1
    return value


def unsigned_same_unit_vectors(rng, cases, scale):
    x = []
    y = []
    for _ in range(cases):
        a = rand_uint(rng, UINT256_MAX // 2, scale)
        b = rand_uint(rng, a, scale)
        x.append(a)
        y.append(b)

    return {
        "x": x,
        "y": y,
        "add": [a + b for a, b in zip(x, y)],
        "sub": [a - b for a, b in zip(x, y)],
        "lt": [a < b for a, b in zip(x, y)],
        "lte": [a <= b for a, b in zip(x, y)],
        "gt": [a > b for a, b in zip(x, y)],
        "gte": [a >= b for a, b in zip(x, y)],
        "eq": [a == b for a, b in zip(x, y)],
        "neq": [a != b for a, b in zip(x, y)],
    }


def signed_same_unit_vectors(rng, cases, scale):
    x = [rand_signed(rng, INT256_MAX // 4, scale) for _ in range(cases)]
    y = [rand_signed(rng, INT256_MAX // 4, scale) for _ in range(cases)]
    return {
        "x": x,
        "y": y,
        "add": [a + b for a, b in zip(x, y)],
        "sub": [a - b for a, b in zip(x, y)],
        "lt": [a < b for a, b in zip(x, y)],
        "lte": [a <= b for a, b in zip(x, y)],
        "gt": [a > b for a, b in zip(x, y)],
        "gte": [a >= b for a, b in zip(x, y)],
        "eq": [a == b for a, b in zip(x, y)],
        "neq": [a != b for a, b in zip(x, y)],
    }


def unsigned_mul_vectors(rng, cases, scale):
    max_operand = 2**128 - 1
    x = [rand_uint(rng, max_operand, scale) for _ in range(cases)]
    y = [rand_uint(rng, max_operand, scale) for _ in range(cases)]
    return {"x": x, "y": y, "expected": [unsigned_mul(a, b, scale) for a, b in zip(x, y)]}


def unsigned_div_vectors(rng, cases, scale):
    x = []
    y = []
    for _ in range(cases):
        denominator = rand_nonzero_uint(rng, 2**128 - 1, scale)
        max_x = (UINT256_MAX - denominator // 2) // scale
        x.append(rand_uint(rng, max_x, scale))
        y.append(denominator)

    return {"x": x, "y": y, "expected": [unsigned_div(a, b, scale) for a, b in zip(x, y)]}


def unsigned_wad_ray_mul_vectors(rng, cases):
    wad = []
    ray = []
    for _ in range(cases):
        wad_value = rand_uint(rng, 2**128 - 1, WAD)
        max_ray = UINT256_MAX if wad_value == 0 else UINT256_MAX // wad_value
        ray_value = rand_uint(rng, min(max_ray, 2**128 - 1), RAY)
        wad.append(wad_value)
        ray.append(ray_value)

    return {"wad": wad, "ray": ray, "expected": [a * b for a, b in zip(wad, ray)]}


def unsigned_rad_ray_div_vectors(rng, cases):
    rad = [rand_uint(rng, UINT256_MAX, RAD) for _ in range(cases)]
    ray = [rand_nonzero_uint(rng, 2**128 - 1, RAY) for _ in range(cases)]
    return {"rad": rad, "ray": ray, "expected": [a // b for a, b in zip(rad, ray)]}


def unsigned_rad_wad_div_vectors(rng, cases):
    rad = [rand_uint(rng, UINT256_MAX, RAD) for _ in range(cases)]
    wad = [rand_nonzero_uint(rng, 2**128 - 1, WAD) for _ in range(cases)]
    return {"rad": rad, "wad": wad, "expected": [a // b for a, b in zip(rad, wad)]}


def signed_mul_vectors(rng, cases, scale):
    max_operand = 2**127 - 1
    x = [rand_signed(rng, max_operand, scale) for _ in range(cases)]
    y = [rand_signed(rng, max_operand, scale) for _ in range(cases)]
    return {"x": x, "y": y, "expected": [signed_mul(a, b, scale) for a, b in zip(x, y)]}


def signed_div_vectors(rng, cases, scale):
    max_x = INT256_MAX // scale
    x = [rand_signed(rng, max_x, scale) for _ in range(cases)]
    y = [rand_nonzero_signed(rng, 2**127 - 1, scale) for _ in range(cases)]
    return {"x": x, "y": y, "expected": [signed_div(a, b, scale) for a, b in zip(x, y)]}


def signed_wad_ray_mul_vectors(rng, cases):
    wad = []
    ray = []
    for _ in range(cases):
        wad_value = rand_signed(rng, 2**127 - 1, WAD)
        max_ray = INT256_MAX if wad_value == 0 else INT256_MAX // abs(wad_value)
        ray_value = rand_signed(rng, min(max_ray, 2**127 - 1), RAY)
        wad.append(wad_value)
        ray.append(ray_value)

    return {"wad": wad, "ray": ray, "expected": [a * b for a, b in zip(wad, ray)]}


def signed_rad_ray_div_vectors(rng, cases):
    rad = [rand_signed(rng, INT256_MAX, RAD) for _ in range(cases)]
    ray = [rand_nonzero_signed(rng, 2**127 - 1, RAY) for _ in range(cases)]
    return {"rad": rad, "ray": ray, "expected": [signed_trunc_div(a, b) for a, b in zip(rad, ray)]}


def signed_rad_wad_div_vectors(rng, cases):
    rad = [rand_signed(rng, INT256_MAX, RAD) for _ in range(cases)]
    wad = [rand_nonzero_signed(rng, 2**127 - 1, WAD) for _ in range(cases)]
    return {"rad": rad, "wad": wad, "expected": [signed_trunc_div(a, b) for a, b in zip(rad, wad)]}


def unsigned_conversion_vectors(rng, cases):
    wad = [rand_uint(rng, UINT256_MAX // WAD_TO_RAD, WAD) for _ in range(cases)]
    ray = [value * WAD_TO_RAY for value in wad]
    rad = [value * WAD_TO_RAD for value in wad]
    lossy_ray = [value + rng.randrange(1, WAD_TO_RAY) for value in ray]
    lossy_rad = [value + rng.randrange(1, RAY_TO_RAD) for value in rad]
    too_large = [INT256_MAX + 1 + rng.randrange(0, 1000) for _ in range(cases)]
    return {
        "wad": wad,
        "ray": ray,
        "rad": rad,
        "lossyRay": lossy_ray,
        "lossyRad": lossy_rad,
        "tooLargeSigned": too_large,
    }


def signed_conversion_vectors(rng, cases):
    wad = [rand_signed(rng, INT256_MAX // WAD_TO_RAD, WAD) for _ in range(cases)]
    ray = [value * WAD_TO_RAY for value in wad]
    rad = [value * WAD_TO_RAD for value in wad]
    lossy_ray = [
        value + (rng.randrange(1, WAD_TO_RAY) if value >= 0 else -rng.randrange(1, WAD_TO_RAY)) for value in ray
    ]
    lossy_rad = [
        value + (rng.randrange(1, RAY_TO_RAD) if value >= 0 else -rng.randrange(1, RAY_TO_RAD)) for value in rad
    ]
    negative = [-rand_nonzero_uint(rng, INT256_MAX, WAD) for _ in range(cases)]
    return {
        "wad": wad,
        "ray": ray,
        "rad": rad,
        "lossyRay": lossy_ray,
        "lossyRad": lossy_rad,
        "negative": negative,
    }


def generate(seed, cases):
    rng = random.Random(seed)
    return {
        "meta": {
            "generator": "tools/generate_typed_math_vectors.py",
            "model": "Python arbitrary-precision integers",
            "seed": seed,
            "cases": cases,
        },
        "unsignedWadSameUnit": unsigned_same_unit_vectors(rng, cases, WAD),
        "unsignedRaySameUnit": unsigned_same_unit_vectors(rng, cases, RAY),
        "unsignedRadSameUnit": unsigned_same_unit_vectors(rng, cases, RAD),
        "unsignedWadMul": unsigned_mul_vectors(rng, cases, WAD),
        "unsignedWadDiv": unsigned_div_vectors(rng, cases, WAD),
        "unsignedRayMul": unsigned_mul_vectors(rng, cases, RAY),
        "unsignedRayDiv": unsigned_div_vectors(rng, cases, RAY),
        "unsignedWadRayMul": unsigned_wad_ray_mul_vectors(rng, cases),
        "unsignedRadRayDiv": unsigned_rad_ray_div_vectors(rng, cases),
        "unsignedRadWadDiv": unsigned_rad_wad_div_vectors(rng, cases),
        "unsignedConversions": unsigned_conversion_vectors(rng, cases),
        "signedWadSameUnit": signed_same_unit_vectors(rng, cases, WAD),
        "signedRaySameUnit": signed_same_unit_vectors(rng, cases, RAY),
        "signedRadSameUnit": signed_same_unit_vectors(rng, cases, RAD),
        "signedWadMul": signed_mul_vectors(rng, cases, WAD),
        "signedWadDiv": signed_div_vectors(rng, cases, WAD),
        "signedRayMul": signed_mul_vectors(rng, cases, RAY),
        "signedRayDiv": signed_div_vectors(rng, cases, RAY),
        "signedWadRayMul": signed_wad_ray_mul_vectors(rng, cases),
        "signedRadRayDiv": signed_rad_ray_div_vectors(rng, cases),
        "signedRadWadDiv": signed_rad_wad_div_vectors(rng, cases),
        "signedConversions": signed_conversion_vectors(rng, cases),
    }


def parse_args():
    parser = argparse.ArgumentParser(description="Generate TypedMath Python BigInt oracle vectors.")
    parser.add_argument("--seed", default="typed-math-oracle", help="Seed for reproducible pseudo-random vectors.")
    parser.add_argument("--cases", type=int, default=16, help="Number of vectors per operation.")
    return parser.parse_args()


def main():
    args = parse_args()
    if args.cases <= 0:
        raise SystemExit("--cases must be greater than zero")

    print(json.dumps(generate(args.seed, args.cases), separators=(",", ":")))


if __name__ == "__main__":
    main()
