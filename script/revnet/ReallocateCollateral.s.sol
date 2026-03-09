// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {REVLoanSource} from "@rev-net/core-v6/src/structs/REVLoanSource.sol";
import {IJBPayoutTerminal} from "@bananapus/core-v6/src/interfaces/IJBPayoutTerminal.sol";

/// @notice Reallocate collateral from one loan to a new loan.
/// @dev Env vars: LOAN_ID, COLLATERAL_COUNT_TO_TRANSFER, REVNET_ID, TOKEN (default ETH),
///   NEW_LOAN_TERMINAL, MIN_BORROW_AMOUNT (default 0), COLLATERAL_COUNT_TO_ADD (default 0),
///   BENEFICIARY (default sender), PREPAID_FEE_PERCENT (default 0)
contract ReallocateCollateral is Base {
    function run() public broadcast {
        uint256 loanId = vm.envUint("LOAN_ID");
        uint256 collateralCountToTransfer = vm.envUint("COLLATERAL_COUNT_TO_TRANSFER");
        uint256 revnetId = vm.envUint("REVNET_ID");
        address newLoanToken = parseToken();
        uint256 minBorrowAmount = vm.envOr("MIN_BORROW_AMOUNT", uint256(0));
        uint256 collateralCountToAdd = vm.envOr("COLLATERAL_COUNT_TO_ADD", uint256(0));
        address payable beneficiary = payable(vm.envOr("BENEFICIARY", msg.sender));
        uint256 prepaidFeePercent = vm.envOr("PREPAID_FEE_PERCENT", uint256(0));

        address newTerminal = vm.envOr("NEW_LOAN_TERMINAL", address(terminalFor(revnetId, newLoanToken)));

        REVLoanSource memory source =
            REVLoanSource({token: newLoanToken, terminal: IJBPayoutTerminal(newTerminal)});

        revLoans().reallocateCollateralFromLoan(
            loanId,
            collateralCountToTransfer,
            source,
            minBorrowAmount,
            collateralCountToAdd,
            beneficiary,
            prepaidFeePercent
        );
    }
}
