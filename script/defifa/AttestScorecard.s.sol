// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IDefifaGovernor} from "@ballkidz/defifa/src/interfaces/IDefifaGovernor.sol";

/// @notice Attest to a submitted scorecard.
/// @dev Env vars: GOVERNOR, GAME_ID, SCORECARD_ID
contract AttestScorecard is Base {
    function run() public broadcast {
        IDefifaGovernor governor = IDefifaGovernor(vm.envAddress("GOVERNOR"));
        uint256 gameId = vm.envUint("GAME_ID");
        uint256 scorecardId = vm.envUint("SCORECARD_ID");

        governor.attestToScorecardFrom(gameId, scorecardId);
    }
}
