// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Base} from "../Base.s.sol";
import {JBPermissionsData} from "@bananapus/core-v6/src/structs/JBPermissionsData.sol";

/// @notice Grant or revoke permissions for an operator.
/// @dev Env vars: OPERATOR, PROJECT_ID, PERMISSION_IDS (comma-separated)
contract SetPermissions is Base {
    function run() public broadcast {
        address operator = vm.envAddress("OPERATOR");
        uint64 projectId = uint64(vm.envUint("PROJECT_ID"));
        uint256[] memory rawIds = vm.envUint("PERMISSION_IDS", ",");

        uint8[] memory permissionIds = new uint8[](rawIds.length);
        for (uint256 i; i < rawIds.length; i++) {
            permissionIds[i] = uint8(rawIds[i]);
        }

        JBPermissionsData memory data =
            JBPermissionsData({operator: operator, projectId: projectId, permissionIds: permissionIds});

        permissions().setPermissionsFor(msg.sender, data);
    }
}
