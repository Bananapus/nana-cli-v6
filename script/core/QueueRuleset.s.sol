// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {JBRulesetConfig} from "@bananapus/core-v6/src/structs/JBRulesetConfig.sol";

/// @notice Queue a new ruleset for an existing project.
/// @dev Env vars: PROJECT_ID, CONFIG_PATH, MEMO
contract QueueRuleset is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        string memory configPath = vm.envString("CONFIG_PATH");
        string memory memo = vm.envOr("MEMO", string(""));

        string memory json = vm.readFile(configPath);
        JBRulesetConfig[] memory rulesetConfigs =
            abi.decode(vm.parseJson(json, ".rulesetConfigurations"), (JBRulesetConfig[]));

        controller().queueRulesetsOf(projectId, rulesetConfigs, memo);
    }
}
