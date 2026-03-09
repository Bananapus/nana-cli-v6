// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBFeeTerminal} from "@bananapus/core-v6/src/interfaces/IJBFeeTerminal.sol";

/// @notice Process held fees for a project.
/// @dev Env vars: PROJECT_ID, TOKEN (default ETH), COUNT
contract ProcessHeldFees is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        address token = parseToken();
        uint256 count = vm.envUint("COUNT");

        IJBFeeTerminal _terminal = IJBFeeTerminal(address(terminalFor(projectId, token)));
        _terminal.processHeldFeesOf(projectId, token, count);
    }
}
