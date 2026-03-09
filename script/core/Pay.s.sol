// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBTerminal} from "@bananapus/core-v6/src/interfaces/IJBTerminal.sol";
import {JBConstants} from "@bananapus/core-v6/src/libraries/JBConstants.sol";

/// @notice Pay a Juicebox project.
/// @dev Env vars: PROJECT_ID, AMOUNT, TOKEN (default ETH), BENEFICIARY (default sender),
///   MIN_TOKENS (default 0), MEMO, METADATA
contract Pay is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 amount = vm.envUint("AMOUNT");
        address token = parseToken();
        address beneficiary = vm.envOr("BENEFICIARY", msg.sender);
        uint256 minTokens = vm.envOr("MIN_TOKENS", uint256(0));
        string memory memo = vm.envOr("MEMO", string(""));
        bytes memory metadata = vm.envOr("METADATA", bytes(""));

        IJBTerminal _terminal = terminalFor(projectId, token);
        _terminal.pay{value: token == JBConstants.NATIVE_TOKEN ? amount : 0}(
            projectId, token, amount, beneficiary, minTokens, memo, metadata
        );
    }
}
