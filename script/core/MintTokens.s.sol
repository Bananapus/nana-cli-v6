// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";

/// @notice Mint project tokens (owner only).
/// @dev Env vars: PROJECT_ID, TOKEN_COUNT, BENEFICIARY, MEMO, USE_RESERVED_PERCENT (default true)
contract MintTokens is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 tokenCount = vm.envUint("TOKEN_COUNT");
        address beneficiary = vm.envAddress("BENEFICIARY");
        string memory memo = vm.envOr("MEMO", string(""));
        bool useReservedPercent = vm.envOr("USE_RESERVED_PERCENT", true);

        controller().mintTokensOf(projectId, tokenCount, beneficiary, memo, useReservedPercent);
    }
}
