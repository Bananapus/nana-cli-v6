// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBTerminal} from "@bananapus/core-v6/src/interfaces/IJBTerminal.sol";
import {JBConstants} from "@bananapus/core-v6/src/libraries/JBConstants.sol";

/// @notice Add funds to a project's balance without minting tokens.
/// @dev Env vars: PROJECT_ID, AMOUNT, TOKEN (default ETH), SHOULD_RETURN_FEES (default false), MEMO, METADATA
contract AddToBalance is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 amount = vm.envUint("AMOUNT");
        address token = parseToken();
        bool shouldReturnFees = vm.envOr("SHOULD_RETURN_FEES", false);
        string memory memo = vm.envOr("MEMO", string(""));
        bytes memory metadata = vm.envOr("METADATA", bytes(""));

        IJBTerminal _terminal = terminalFor(projectId, token);
        _terminal.addToBalanceOf{value: token == JBConstants.NATIVE_TOKEN ? amount : 0}(
            projectId, token, amount, shouldReturnFees, memo, metadata
        );
    }
}
