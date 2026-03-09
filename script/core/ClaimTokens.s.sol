// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";

/// @notice Convert credit tokens to ERC-20.
/// @dev Env vars: PROJECT_ID, AMOUNT, HOLDER (default sender), BENEFICIARY (default sender)
contract ClaimTokens is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 amount = vm.envUint("AMOUNT");
        address holder = vm.envOr("HOLDER", msg.sender);
        address beneficiary = vm.envOr("BENEFICIARY", msg.sender);

        tokens().claimTokensFor(holder, projectId, amount, beneficiary);
    }
}
