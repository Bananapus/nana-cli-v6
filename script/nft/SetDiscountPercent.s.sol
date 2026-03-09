// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";

/// @notice Set the discount percent for an NFT tier.
/// @dev Env vars: HOOK, TIER_ID, DISCOUNT_PERCENT (0-200, where 200 = 100% discount)
contract SetDiscountPercent is Base {
    function run() public broadcast {
        IJB721TiersHook hook = IJB721TiersHook(vm.envAddress("HOOK"));
        uint256 tierId = vm.envUint("TIER_ID");
        uint256 discountPercent = vm.envUint("DISCOUNT_PERCENT");

        hook.setDiscountPercentOf(tierId, discountPercent);
    }
}
