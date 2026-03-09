// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";
import {JB721TierConfig} from "@bananapus/721-hook-v6/src/structs/JB721TierConfig.sol";

/// @notice Add or remove NFT tiers from a 721 hook.
/// @dev Env vars: HOOK, CONFIG_PATH (JSON with .tiersToAdd and .tierIdsToRemove)
contract AdjustTiers is Base {
    function run() public broadcast {
        IJB721TiersHook hook = IJB721TiersHook(vm.envAddress("HOOK"));
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        JB721TierConfig[] memory tiersToAdd = abi.decode(vm.parseJson(json, ".tiersToAdd"), (JB721TierConfig[]));
        uint256[] memory tierIdsToRemove = abi.decode(vm.parseJson(json, ".tierIdsToRemove"), (uint256[]));

        hook.adjustTiers(tiersToAdd, tierIdsToRemove);
    }
}
