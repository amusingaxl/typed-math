// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.30;

/// @notice Signed wad-scale delta applied to unsigned wad state.
type WadDelta is int256;
/// @notice Signed ray-scale delta applied to unsigned ray state.
type RayDelta is int256;
/// @notice Signed rad-scale delta applied to unsigned rad state.
type RadDelta is int256;

/// @notice Raised when a signed delta operation cannot fit in int256.
error SignedOverflow();
