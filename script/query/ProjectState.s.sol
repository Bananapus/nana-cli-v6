// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {console} from "forge-std/console.sol";
import {Base} from "../Base.s.sol";
import {IJBTerminal} from "@bananapus/core-v6/src/interfaces/IJBTerminal.sol";
import {JBRuleset} from "@bananapus/core-v6/src/structs/JBRuleset.sol";
import {JBRulesetMetadata} from "@bananapus/core-v6/src/structs/JBRulesetMetadata.sol";

/// @notice Query full project state snapshot.
/// @dev Env vars: PROJECT_ID
contract ProjectState is Base {
    function run() public view {
        uint256 projectId = vm.envUint("PROJECT_ID");

        address owner = projects().ownerOf(projectId);
        console.log("Owner", owner);

        uint256 totalSupply = tokens().totalSupplyOf(projectId);
        console.log("Total supply", totalSupply);

        uint256 pendingReserved = controller().pendingReservedTokenBalanceOf(projectId);
        console.log("Pending reserved tokens", pendingReserved);

        (JBRuleset memory ruleset, JBRulesetMetadata memory metadata) = controller().currentRulesetOf(projectId);
        console.log("Ruleset ID", ruleset.id);
        console.log("Ruleset cycle", ruleset.cycleNumber);
        console.log("Weight", ruleset.weight);
        console.log("Duration", ruleset.duration);
        console.log("Reserved percent", metadata.reservedPercent);
        console.log("Cash out tax rate", metadata.cashOutTaxRate);

        IJBTerminal[] memory _terminals = directory().terminalsOf(projectId);
        console.log("Terminal count", _terminals.length);
        for (uint256 i; i < _terminals.length; i++) {
            console.log("Terminal", address(_terminals[i]));
        }
    }
}
