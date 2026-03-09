// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBCashOutTerminal} from "@bananapus/core-v6/src/interfaces/IJBCashOutTerminal.sol";

/// @notice Cash out project tokens for underlying assets.
/// @dev Env vars: PROJECT_ID, CASH_OUT_COUNT, TOKEN (default ETH), BENEFICIARY (default sender),
///   MIN_RECLAIMED (default 0), METADATA
contract CashOut is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 cashOutCount = vm.envUint("CASH_OUT_COUNT");
        address token = parseToken();
        address payable beneficiary = payable(vm.envOr("BENEFICIARY", msg.sender));
        uint256 minReclaimed = vm.envOr("MIN_RECLAIMED", uint256(0));
        bytes memory metadata = vm.envOr("METADATA", bytes(""));

        IJBCashOutTerminal _terminal = IJBCashOutTerminal(address(terminalFor(projectId, token)));
        _terminal.cashOutTokensOf(msg.sender, projectId, cashOutCount, token, minReclaimed, beneficiary, metadata);
    }
}
