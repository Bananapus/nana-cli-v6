// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {JBRulesetConfig} from "@bananapus/core-v6/src/structs/JBRulesetConfig.sol";
import {JBTerminalConfig} from "@bananapus/core-v6/src/structs/JBTerminalConfig.sol";

/// @notice Launch a new Juicebox project.
/// @dev Env vars: OWNER, PROJECT_URI, CONFIG_PATH, MEMO
contract LaunchProject is Base {
    function run() public broadcast {
        address owner = vm.envAddress("OWNER");
        string memory projectUri = vm.envString("PROJECT_URI");
        string memory configPath = vm.envString("CONFIG_PATH");
        string memory memo = vm.envOr("MEMO", string(""));

        string memory json = vm.readFile(configPath);
        JBRulesetConfig[] memory rulesetConfigs =
            abi.decode(vm.parseJson(json, ".rulesetConfigurations"), (JBRulesetConfig[]));
        JBTerminalConfig[] memory terminalConfigs =
            abi.decode(vm.parseJson(json, ".terminalConfigurations"), (JBTerminalConfig[]));

        controller().launchProjectFor(owner, projectUri, rulesetConfigs, terminalConfigs, memo);
    }
}
