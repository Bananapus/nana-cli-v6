// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {JBSingleAllowance} from "@bananapus/core-v6/src/structs/JBSingleAllowance.sol";

/// @notice Repay a revnet loan.
/// @dev Env vars: LOAN_ID, MAX_REPAY_AMOUNT (default max uint), COLLATERAL_COUNT_TO_RETURN (default max uint),
///   BENEFICIARY (default sender)
contract RepayLoan is Base {
    function run() public broadcast {
        uint256 loanId = vm.envUint("LOAN_ID");
        uint256 maxRepayBorrowAmount = vm.envOr("MAX_REPAY_AMOUNT", type(uint256).max);
        uint256 collateralCountToReturn = vm.envOr("COLLATERAL_COUNT_TO_RETURN", type(uint256).max);
        address payable beneficiary = payable(vm.envOr("BENEFICIARY", msg.sender));

        JBSingleAllowance memory allowance;

        revLoans().repayLoan(loanId, maxRepayBorrowAmount, collateralCountToReturn, beneficiary, allowance);
    }
}
