// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBPayoutTerminal} from "@bananapus/core-v6/src/interfaces/IJBPayoutTerminal.sol";

/// @notice Distribute payouts to splits.
/// @dev Env vars: PROJECT_ID, AMOUNT, TOKEN (default ETH), CURRENCY, MIN_TOKENS_OUT (default 0)
contract SendPayouts is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 amount = vm.envUint("AMOUNT");
        address token = parseToken();
        uint256 currency = vm.envUint("CURRENCY");
        uint256 minTokensOut = vm.envOr("MIN_TOKENS_OUT", uint256(0));

        IJBPayoutTerminal _terminal = IJBPayoutTerminal(address(terminalFor(projectId, token)));
        _terminal.sendPayoutsOf(projectId, token, amount, currency, minTokensOut);
    }
}
