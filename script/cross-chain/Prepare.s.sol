// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBSucker} from "@bananapus/suckers-v6/src/interfaces/IJBSucker.sol";

/// @notice Prepare a cross-chain token transfer by cashing out project tokens into the outbox tree.
/// @dev Env vars: SUCKER, AMOUNT, BENEFICIARY, TOKEN (default ETH), MIN_TOKENS_RECLAIMED (default 0)
contract Prepare is Base {
    function run() public broadcast {
        IJBSucker sucker = IJBSucker(vm.envAddress("SUCKER"));
        address token = parseToken();
        uint256 amount = vm.envUint("AMOUNT");
        address beneficiary = vm.envAddress("BENEFICIARY");
        uint256 minTokensReclaimed = vm.envOr("MIN_TOKENS_RECLAIMED", uint256(0));

        sucker.prepare(amount, bytes32(uint256(uint160(beneficiary))), minTokensReclaimed, token);
    }
}
