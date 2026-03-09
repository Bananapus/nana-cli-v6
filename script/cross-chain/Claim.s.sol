// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBSucker} from "@bananapus/suckers-v6/src/interfaces/IJBSucker.sol";
import {JBClaim} from "@bananapus/suckers-v6/src/structs/JBClaim.sol";

/// @notice Claim bridged tokens on the destination chain.
/// @dev Env vars: SUCKER, CONFIG_PATH (JSON with .claims array containing merkle proofs)
contract Claim is Base {
    function run() public broadcast {
        IJBSucker sucker = IJBSucker(vm.envAddress("SUCKER"));
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        JBClaim[] memory claims = abi.decode(vm.parseJson(json, ".claims"), (JBClaim[]));

        sucker.claim(claims);
    }
}
