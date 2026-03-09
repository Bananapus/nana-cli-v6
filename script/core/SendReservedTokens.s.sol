// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";

/// @notice Distribute pending reserved tokens to splits.
/// @dev Env vars: PROJECT_ID
contract SendReservedTokens is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        controller().sendReservedTokensToSplitsOf(projectId);
    }
}
