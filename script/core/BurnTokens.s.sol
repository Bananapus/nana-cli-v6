// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";

/// @notice Burn project tokens.
/// @dev Env vars: PROJECT_ID, TOKEN_COUNT, HOLDER (default sender), MEMO
contract BurnTokens is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 tokenCount = vm.envUint("TOKEN_COUNT");
        address holder = vm.envOr("HOLDER", msg.sender);
        string memory memo = vm.envOr("MEMO", string(""));

        controller().burnTokensOf(holder, projectId, tokenCount, memo);
    }
}
