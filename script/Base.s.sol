// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Script} from "forge-std/Script.sol";
import {IJBController} from "@bananapus/core-v6/src/interfaces/IJBController.sol";
import {IJBDirectory} from "@bananapus/core-v6/src/interfaces/IJBDirectory.sol";
import {IJBMultiTerminal} from "@bananapus/core-v6/src/interfaces/IJBMultiTerminal.sol";
import {IJBPermissions} from "@bananapus/core-v6/src/interfaces/IJBPermissions.sol";
import {IJBProjects} from "@bananapus/core-v6/src/interfaces/IJBProjects.sol";
import {IJBTokens} from "@bananapus/core-v6/src/interfaces/IJBTokens.sol";
import {IJBSplits} from "@bananapus/core-v6/src/interfaces/IJBSplits.sol";
import {IJBPrices} from "@bananapus/core-v6/src/interfaces/IJBPrices.sol";
import {IJBRulesets} from "@bananapus/core-v6/src/interfaces/IJBRulesets.sol";
import {IJBTerminal} from "@bananapus/core-v6/src/interfaces/IJBTerminal.sol";
import {IREVDeployer} from "@rev-net/core-v6/src/interfaces/IREVDeployer.sol";
import {IREVLoans} from "@rev-net/core-v6/src/interfaces/IREVLoans.sol";
import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";
import {IJBSucker} from "@bananapus/suckers-v6/src/interfaces/IJBSucker.sol";
import {JBConstants} from "@bananapus/core-v6/src/libraries/JBConstants.sol";

/// @notice Shared base for all CLI scripts. Resolves protocol addresses from env vars.
/// @dev Set JB_DIRECTORY, JB_CONTROLLER, etc. via env vars or profiles.
abstract contract Base is Script {
    function directory() internal view returns (IJBDirectory) {
        return IJBDirectory(vm.envAddress("JB_DIRECTORY"));
    }

    function controller() internal view returns (IJBController) {
        return IJBController(vm.envAddress("JB_CONTROLLER"));
    }

    function terminal() internal view returns (IJBMultiTerminal) {
        return IJBMultiTerminal(vm.envAddress("JB_TERMINAL"));
    }

    function permissions() internal view returns (IJBPermissions) {
        return IJBPermissions(vm.envAddress("JB_PERMISSIONS"));
    }

    function projects() internal view returns (IJBProjects) {
        return IJBProjects(vm.envAddress("JB_PROJECTS"));
    }

    function tokens() internal view returns (IJBTokens) {
        return IJBTokens(vm.envAddress("JB_TOKENS"));
    }

    function splits() internal view returns (IJBSplits) {
        return IJBSplits(vm.envAddress("JB_SPLITS"));
    }

    function prices() internal view returns (IJBPrices) {
        return IJBPrices(vm.envAddress("JB_PRICES"));
    }

    function rulesets() internal view returns (IJBRulesets) {
        return IJBRulesets(vm.envAddress("JB_RULESETS"));
    }

    function revDeployer() internal view returns (IREVDeployer) {
        return IREVDeployer(vm.envAddress("REV_DEPLOYER"));
    }

    function revLoans() internal view returns (IREVLoans) {
        return IREVLoans(vm.envAddress("REV_LOANS"));
    }

    /// @dev Resolves the primary terminal for a project + token pair.
    function terminalFor(uint256 projectId, address token) internal view returns (IJBTerminal) {
        return directory().primaryTerminalOf(projectId, token);
    }

    /// @dev Parses TOKEN env var. Defaults to native ETH.
    function parseToken() internal view returns (address) {
        return vm.envOr("TOKEN", JBConstants.NATIVE_TOKEN);
    }

    modifier broadcast() {
        vm.startBroadcast();
        _;
        vm.stopBroadcast();
    }
}
