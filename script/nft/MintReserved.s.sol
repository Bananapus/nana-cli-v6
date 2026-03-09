// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";

/// @notice Mint pending reserved NFTs for a specific tier.
/// @dev Env vars: HOOK, TIER_ID, COUNT
contract MintReserved is Base {
    function run() public broadcast {
        IJB721TiersHook hook = IJB721TiersHook(vm.envAddress("HOOK"));
        uint256 tierId = vm.envUint("TIER_ID");
        uint256 count = vm.envUint("COUNT");

        hook.mintPendingReservesFor(tierId, count);
    }
}
