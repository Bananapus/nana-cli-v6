// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {console} from "forge-std/console.sol";
import {Base} from "../Base.s.sol";
import {IJBTerminal} from "@bananapus/core-v6/src/interfaces/IJBTerminal.sol";
import {JBAccountingContext} from "@bananapus/core-v6/src/structs/JBAccountingContext.sol";

/// @notice Query current surplus for a project.
/// @dev Env vars: PROJECT_ID, TOKEN (default ETH), DECIMALS (default 18), CURRENCY
contract Surplus is Base {
    function run() public view {
        uint256 projectId = vm.envUint("PROJECT_ID");
        address token = parseToken();
        uint256 decimals = vm.envOr("DECIMALS", uint256(18));
        uint256 currency = vm.envOr("CURRENCY", uint256(uint160(token)));

        IJBTerminal _terminal = terminalFor(projectId, token);
        JBAccountingContext[] memory contexts = _terminal.accountingContextsOf(projectId);

        uint256 surplus = _terminal.currentSurplusOf(projectId, contexts, decimals, currency);

        console.log("Surplus", surplus);
    }
}
