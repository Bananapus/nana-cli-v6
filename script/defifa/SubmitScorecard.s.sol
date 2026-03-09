// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IDefifaGovernor} from "@ballkidz/defifa/src/interfaces/IDefifaGovernor.sol";
import {DefifaTierCashOutWeight} from "@ballkidz/defifa/src/structs/DefifaTierCashOutWeight.sol";

/// @notice Submit a scorecard for a Defifa game.
/// @dev Env vars: GOVERNOR, GAME_ID, CONFIG_PATH (JSON with .tierWeights array)
contract SubmitScorecard is Base {
    function run() public broadcast {
        IDefifaGovernor governor = IDefifaGovernor(vm.envAddress("GOVERNOR"));
        uint256 gameId = vm.envUint("GAME_ID");
        string memory configPath = vm.envString("CONFIG_PATH");

        string memory json = vm.readFile(configPath);
        DefifaTierCashOutWeight[] memory tierWeights =
            abi.decode(vm.parseJson(json, ".tierWeights"), (DefifaTierCashOutWeight[]));

        governor.submitScorecardFor(gameId, tierWeights);
    }
}
