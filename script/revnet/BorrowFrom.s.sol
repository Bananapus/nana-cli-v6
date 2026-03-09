// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {REVLoanSource} from "@rev-net/core-v6/src/structs/REVLoanSource.sol";
import {IJBPayoutTerminal} from "@bananapus/core-v6/src/interfaces/IJBPayoutTerminal.sol";

/// @notice Borrow against revnet token collateral.
/// @dev Env vars: REVNET_ID, COLLATERAL_COUNT, MIN_BORROW_AMOUNT (default 0), TOKEN (default ETH),
///   LOAN_TERMINAL, BENEFICIARY (default sender), PREPAID_FEE_PERCENT (default 0)
contract BorrowFrom is Base {
    function run() public broadcast {
        uint256 revnetId = vm.envUint("REVNET_ID");
        uint256 collateralCount = vm.envUint("COLLATERAL_COUNT");
        uint256 minBorrowAmount = vm.envOr("MIN_BORROW_AMOUNT", uint256(0));
        address loanToken = parseToken();
        address payable beneficiary = payable(vm.envOr("BENEFICIARY", msg.sender));
        uint256 prepaidFeePercent = vm.envOr("PREPAID_FEE_PERCENT", uint256(0));

        address loanTerminal = vm.envOr("LOAN_TERMINAL", address(terminalFor(revnetId, loanToken)));

        REVLoanSource memory source =
            REVLoanSource({token: loanToken, terminal: IJBPayoutTerminal(loanTerminal)});

        revLoans().borrowFrom(revnetId, source, minBorrowAmount, collateralCount, beneficiary, prepaidFeePercent);
    }
}
