// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {console} from "forge-std/console.sol";
import {Base} from "../Base.s.sol";
import {JBRuleset} from "@bananapus/core-v6/src/structs/JBRuleset.sol";
import {JBRulesetMetadata} from "@bananapus/core-v6/src/structs/JBRulesetMetadata.sol";

/// @notice Query the current active ruleset for a project.
/// @dev Env vars: PROJECT_ID
contract CurrentRuleset is Base {
    function run() public view {
        uint256 projectId = vm.envUint("PROJECT_ID");

        (JBRuleset memory ruleset, JBRulesetMetadata memory metadata) = controller().currentRulesetOf(projectId);

        console.log("Ruleset ID", ruleset.id);
        console.log("Cycle number", ruleset.cycleNumber);
        console.log("Based on ID", ruleset.basedOnId);
        console.log("Start", ruleset.start);
        console.log("Duration", ruleset.duration);
        console.log("Weight", ruleset.weight);
        console.log("Weight cut percent", ruleset.weightCutPercent);
        console.log("Approval hook", address(ruleset.approvalHook));
        console.log("Reserved percent", metadata.reservedPercent);
        console.log("Cash out tax rate", metadata.cashOutTaxRate);
        console.log("Base currency", metadata.baseCurrency);
        console.log("Pause pay", metadata.pausePay);
        console.log("Allow owner minting", metadata.allowOwnerMinting);
        console.log("Hold fees", metadata.holdFees);
        console.log("Use data hook (pay)", metadata.useDataHookForPay);
        console.log("Use data hook (cashout)", metadata.useDataHookForCashOut);
        console.log("Data hook", metadata.dataHook);
    }
}
