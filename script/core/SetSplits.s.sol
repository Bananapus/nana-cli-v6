// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {JBSplitGroup} from "@bananapus/core-v6/src/structs/JBSplitGroup.sol";

/// @notice Configure split groups for a project.
/// @dev Env vars: PROJECT_ID, RULESET_ID, CONFIG_PATH (JSON with .splitGroups array)
contract SetSplits is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 rulesetId = vm.envUint("RULESET_ID");
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        JBSplitGroup[] memory splitGroups = abi.decode(vm.parseJson(json, ".splitGroups"), (JBSplitGroup[]));

        splits().setSplitGroupsOf(projectId, rulesetId, splitGroups);
    }
}
