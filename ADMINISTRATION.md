# Administration

Admin privileges and their scope in nana-cli-v6.

## Overview

This repo contains no deployed contracts. It is a CLI tooling layer that wraps Foundry `forge script` invocations against the on-chain Juicebox V6 protocol. All admin enforcement happens in the protocol contracts themselves -- the CLI simply constructs and broadcasts transactions on behalf of the signing wallet.

The CLI has three surfaces: a shell dispatcher (`cli/jb`), Foundry scripts (`script/`), and an MCP server (`mcp/server.ts`). All three invoke the same underlying scripts. None of them hold keys, store state, or have on-chain privileges of their own.

## Deployment Ownership

**LaunchProject** (`script/core/LaunchProject.s.sol`) -- The `OWNER` env var determines who receives the ERC-721 project NFT and therefore owns the project. The broadcaster (signer) does not automatically become the owner; ownership is explicitly set by the caller.

**DeployRevnet** (`script/revnet/DeployRevnet.s.sol`) -- Deploys via `IREVDeployer.deployFor`. The revnet deployer contract becomes the project's controller. Ownership is determined by the `REVConfig` passed in the JSON config file, not by the broadcaster.

**LaunchGame** (`script/defifa/LaunchGame.s.sol`) -- Deploys via `IDefifaDeployer.launchGameWith`. Game governance is determined by the Defifa governor contract, not the broadcaster.

**DeploySuckers** (`script/cross-chain/DeploySuckers.s.sol`) -- Deploys sucker pairs via `IREVDeployer.deploySuckersFor`. Requires `DEPLOY_SUCKERS` permission on the revnet. The suckers are owned by the protocol, not the broadcaster.

In all cases, the broadcaster's wallet is used only to pay gas. Post-deployment ownership is determined by the protocol's own rules and the configuration parameters passed to each script.

## Script Configuration

### Owner/Operator-Gated Scripts

These scripts call protocol functions that enforce on-chain access control. The broadcaster must be the project owner or an authorized operator (via JBPermissions) for the target project.

| Script | CLI Command | Protocol Function | Required Role |
|--------|-------------|-------------------|---------------|
| `QueueRuleset.s.sol` | `queue-ruleset` | `controller.queueRulesetsOf` | Owner or operator with `QUEUE_RULESETS` permission |
| `MintTokens.s.sol` | `mint-tokens` | `controller.mintTokensOf` | Owner or operator with `MINT_TOKENS` permission; ruleset must allow owner minting |
| `SetSplits.s.sol` | `set-splits` | `splits.setSplitGroupsOf` | Owner or operator with `SET_SPLITS` permission |
| `SetPermissions.s.sol` | `set-permissions` | `permissions.setPermissionsFor` | Caller is `msg.sender` (grants permissions FROM the signer's account) |
| `SendPayouts.s.sol` | `send-payouts` | `terminal.sendPayoutsOf` | Anyone (but bound by payout limits set in ruleset) |
| `UseAllowance.s.sol` | `use-allowance` | `terminal.useAllowanceOf` | Owner or operator with `USE_ALLOWANCE` permission |
| `SendReservedTokens.s.sol` | `send-reserved-tokens` | `controller.sendReservedTokensToSplitsOf` | Anyone (distributes to pre-configured splits) |
| `ProcessHeldFees.s.sol` | `process-held-fees` | `terminal.processHeldFeesOf` | Anyone (processes fees after 28-day hold) |
| `AdjustTiers.s.sol` | `adjust-tiers` | `hook.adjustTiers` | Owner or operator with appropriate 721 hook permission |
| `SetDiscountPercent.s.sol` | `set-discount-percent` | `hook.setDiscountPercentOf` | Owner or operator with appropriate 721 hook permission |
| `MintReserved.s.sol` | `mint-reserved-nfts` | `hook.mintPendingReservesFor` | Anyone (mints to pre-configured reserved beneficiary) |
| `DeploySuckers.s.sol` | `deploy-suckers` | `revDeployer.deploySuckersFor` | Owner or operator with `DEPLOY_SUCKERS` permission |

### Permissionless Scripts

These scripts can be called by any wallet. Access control is either absent or enforced per-user by the protocol.

| Script | CLI Command | Protocol Function | Access |
|--------|-------------|-------------------|--------|
| `Pay.s.sol` | `pay` | `terminal.pay` | Anyone |
| `CashOut.s.sol` | `cashout` | `terminal.cashOutTokensOf` | Any token holder (burns their own tokens) |
| `BurnTokens.s.sol` | `burn-tokens` | `controller.burnTokensOf` | Holder or operator with `BURN_TOKENS` permission |
| `ClaimTokens.s.sol` | `claim-tokens` | `tokens.claimTokensFor` | Holder or operator |
| `AddToBalance.s.sol` | `add-to-balance` | `terminal.addToBalanceOf` | Anyone |
| `BorrowFrom.s.sol` | `borrow` | `revLoans.borrowFrom` | Any token holder (uses their own collateral) |
| `RepayLoan.s.sol` | `repay-loan` | `revLoans.repayLoan` | Loan owner or anyone repaying on their behalf |
| `ReallocateCollateral.s.sol` | `reallocate-collateral` | `revLoans.reallocateCollateralFromLoan` | Loan owner |
| `Prepare.s.sol` | `prepare-bridge` | `sucker.prepare` | Any token holder |
| `Claim.s.sol` | `claim-bridge` | `sucker.claim` | Anyone with valid merkle proof |
| `SubmitScorecard.s.sol` | `submit-scorecard` | `governor.submitScorecardFor` | Anyone (governance voting) |
| `AttestScorecard.s.sol` | `attest-scorecard` | `governor.attestToScorecardFrom` | Anyone (governance voting) |

### Query Scripts (Read-Only)

Query scripts (`script/query/`) are `view` functions. They read on-chain state and log results. They require no permissions and cannot modify state.

- `ProjectState.s.sol` -- Owner, token supply, ruleset, terminals.
- `CurrentRuleset.s.sol` -- Active ruleset details and metadata flags.
- `Surplus.s.sol` -- Current project surplus in a given token.
- `TokenBalance.s.sol` -- Credit and ERC-20 balances for a holder.

## Chain Profiles

Chain profiles (`profiles/*.toml`) store contract addresses and RPC URLs. They determine which deployed protocol instance a command targets. A misconfigured profile could cause a script to target the wrong contracts, but cannot grant additional privileges -- the on-chain contracts still enforce their own access control.

The MCP server (`mcp/server.ts`) exposes a `broadcast` boolean parameter. When `false` (the default), scripts run as simulations. When `true`, transactions are signed and sent. The MCP server does not store or manage private keys; it delegates signing to the Foundry environment.

## Admin Boundaries

The CLI and its scripts **cannot**:

- Bypass on-chain access control. All permission checks happen in the protocol contracts.
- Modify protocol-level parameters (fee rate, fee beneficiary project, feeless addresses). Those are governed by the protocol owner (project ID 1), not by CLI users.
- Upgrade or migrate contracts. The CLI calls existing deployed contracts at fixed addresses.
- Access funds without proper authorization. Payouts, allowances, and cash-outs are all bound by the ruleset configuration and permission system.
- Persist any on-chain state of their own. The CLI is stateless tooling.

The only trust surface is operational: the signer must protect their private key, verify the RPC endpoint, and confirm that chain profile addresses are correct before broadcasting.
