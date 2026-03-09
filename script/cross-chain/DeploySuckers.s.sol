// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {REVSuckerDeploymentConfig} from "@rev-net/core-v6/src/structs/REVSuckerDeploymentConfig.sol";

/// @notice Deploy sucker pairs for cross-chain bridging.
/// @dev Env vars: REVNET_ID, CONFIG_PATH (JSON with .suckerDeploymentConfiguration)
contract DeploySuckers is Base {
    function run() public broadcast {
        uint256 revnetId = vm.envUint("REVNET_ID");
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        REVSuckerDeploymentConfig memory suckerConfig =
            abi.decode(vm.parseJson(json, ".suckerDeploymentConfiguration"), (REVSuckerDeploymentConfig));

        revDeployer().deploySuckersFor(revnetId, suckerConfig);
    }
}
