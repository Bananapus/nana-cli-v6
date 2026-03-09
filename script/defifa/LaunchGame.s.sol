// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IDefifaDeployer} from "@ballkidz/defifa/src/interfaces/IDefifaDeployer.sol";
import {DefifaLaunchProjectData} from "@ballkidz/defifa/src/structs/DefifaLaunchProjectData.sol";

/// @notice Launch a Defifa prediction game.
/// @dev Env vars: DEFIFA_DEPLOYER, CONFIG_PATH
contract LaunchGame is Base {
    function run() public broadcast {
        IDefifaDeployer deployer = IDefifaDeployer(vm.envAddress("DEFIFA_DEPLOYER"));
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        DefifaLaunchProjectData memory launchData =
            abi.decode(vm.parseJson(json), (DefifaLaunchProjectData));

        deployer.launchGameWith(launchData);
    }
}
