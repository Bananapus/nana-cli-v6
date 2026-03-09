// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {REVConfig} from "@rev-net/core-v6/src/structs/REVConfig.sol";
import {REVSuckerDeploymentConfig} from "@rev-net/core-v6/src/structs/REVSuckerDeploymentConfig.sol";
import {JBTerminalConfig} from "@bananapus/core-v6/src/structs/JBTerminalConfig.sol";

/// @notice Deploy a revnet (autonomous revenue network).
/// @dev Env vars: REVNET_ID, CONFIG_PATH
contract DeployRevnet is Base {
    function run() public broadcast {
        uint256 revnetId = vm.envUint("REVNET_ID");
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        REVConfig memory config = abi.decode(vm.parseJson(json, ".configuration"), (REVConfig));
        JBTerminalConfig[] memory terminalConfigs =
            abi.decode(vm.parseJson(json, ".terminalConfigurations"), (JBTerminalConfig[]));
        REVSuckerDeploymentConfig memory suckerConfig =
            abi.decode(vm.parseJson(json, ".suckerDeploymentConfiguration"), (REVSuckerDeploymentConfig));

        revDeployer().deployFor(revnetId, config, terminalConfigs, suckerConfig);
    }
}
