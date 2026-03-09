// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {console} from "forge-std/console.sol";
import {Base} from "../Base.s.sol";

/// @notice Query token balances for a holder.
/// @dev Env vars: PROJECT_ID, HOLDER
contract TokenBalance is Base {
    function run() public view {
        uint256 projectId = vm.envUint("PROJECT_ID");
        address holder = vm.envAddress("HOLDER");

        uint256 totalBalance = tokens().totalBalanceOf(holder, projectId);
        uint256 creditBalance = tokens().creditBalanceOf(holder, projectId);
        uint256 erc20Balance = totalBalance - creditBalance;

        console.log("Total balance", totalBalance);
        console.log("Credit balance", creditBalance);
        console.log("ERC-20 balance", erc20Balance);
    }
}
