// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {IJBPayoutTerminal} from "@bananapus/core-v6/src/interfaces/IJBPayoutTerminal.sol";

/// @notice Withdraw from surplus allowance.
/// @dev Env vars: PROJECT_ID, AMOUNT, TOKEN (default ETH), CURRENCY, MIN_TOKENS_OUT (default 0),
///   BENEFICIARY (default sender), FEE_BENEFICIARY (default sender), MEMO
contract UseAllowance is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        uint256 amount = vm.envUint("AMOUNT");
        address token = parseToken();
        uint256 currency = vm.envUint("CURRENCY");
        uint256 minTokensOut = vm.envOr("MIN_TOKENS_OUT", uint256(0));
        address payable beneficiary = payable(vm.envOr("BENEFICIARY", msg.sender));
        address payable feeBeneficiary = payable(vm.envOr("FEE_BENEFICIARY", msg.sender));
        string memory memo = vm.envOr("MEMO", string(""));

        IJBPayoutTerminal _terminal = IJBPayoutTerminal(address(terminalFor(projectId, token)));
        _terminal.useAllowanceOf(projectId, token, amount, currency, minTokensOut, beneficiary, feeBeneficiary, memo);
    }
}
