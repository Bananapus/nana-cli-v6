# nana-cli-v6

CLI utility for Juicebox V6 that enables people and AI agents to interact with the protocol from their local machines.

## Architecture

```
Forge Scripts (Solidity)           <- Source of truth
    |           |           |
Shell CLI    MCP Server    Claude Code Skills
(bash)       (Node)        (.md)
```

All three surfaces are thin dispatchers. They translate their input format into env vars and call `forge script`.

## Setup

```bash
# Install dependencies
npm install

# Build Solidity
forge build

# Make CLI executable
chmod +x cli/jb
```

## Shell CLI

```bash
# Pay a project (dry-run by default)
./cli/jb pay --project 1 --amount 1ether --chain optimism

# Cash out tokens
./cli/jb cashout --project 1 --count 1000e18 --chain base

# Deploy a revnet from config
./cli/jb deploy-revnet --config ./my-revnet.json --chain ethereum

# Query project state
./cli/jb query-project --project 1 --chain optimism

# Actually send the transaction
./cli/jb pay --project 1 --amount 1ether --chain optimism --broadcast --private-key $KEY
```

### Universal Flags

| Flag | Description |
|------|-------------|
| `--chain <name>` | Network profile: `local`, `ethereum`, `optimism`, `base`, `arbitrum` |
| `--broadcast` | Send real transaction (default: dry-run simulation) |
| `--private-key <key>` | Signing key |
| `--ledger` | Use Ledger hardware wallet |
| `--trezor` | Use Trezor hardware wallet |
| `--keystore <path>` | Use encrypted keystore |
| `--rpc-url <url>` | Override RPC endpoint |

## MCP Server

For AI agents. Exposes each operation as a typed MCP tool.

```json
{
  "mcpServers": {
    "juicebox": {
      "command": "node",
      "args": ["path/to/nana-cli-v6/mcp/dist/server.js"]
    }
  }
}
```

Build first: `cd mcp && npm run build`

## Operations

### Core (14)

| Command | Script | Description |
|---------|--------|-------------|
| `pay` | `core/Pay.s.sol` | Pay a project, receive tokens |
| `cashout` | `core/CashOut.s.sol` | Burn tokens, reclaim surplus |
| `send-payouts` | `core/SendPayouts.s.sol` | Distribute payouts to splits |
| `use-allowance` | `core/UseAllowance.s.sol` | Withdraw from surplus allowance |
| `add-to-balance` | `core/AddToBalance.s.sol` | Add funds without minting |
| `launch-project` | `core/LaunchProject.s.sol` | Launch a new project |
| `queue-ruleset` | `core/QueueRuleset.s.sol` | Queue a new ruleset |
| `mint-tokens` | `core/MintTokens.s.sol` | Owner-mint tokens |
| `burn-tokens` | `core/BurnTokens.s.sol` | Burn tokens |
| `claim-tokens` | `core/ClaimTokens.s.sol` | Convert credits to ERC-20 |
| `set-splits` | `core/SetSplits.s.sol` | Configure payout splits |
| `set-permissions` | `core/SetPermissions.s.sol` | Grant/revoke permissions |
| `send-reserved-tokens` | `core/SendReservedTokens.s.sol` | Distribute reserved tokens |
| `process-held-fees` | `core/ProcessHeldFees.s.sol` | Process held fees |

### Revnet (4)

| Command | Script | Description |
|---------|--------|-------------|
| `deploy-revnet` | `revnet/DeployRevnet.s.sol` | Deploy an autonomous revnet |
| `borrow` | `revnet/BorrowFrom.s.sol` | Borrow against token collateral |
| `repay-loan` | `revnet/RepayLoan.s.sol` | Repay a loan |
| `reallocate-collateral` | `revnet/ReallocateCollateral.s.sol` | Move collateral between loans |

### NFT (3)

| Command | Script | Description |
|---------|--------|-------------|
| `adjust-tiers` | `nft/AdjustTiers.s.sol` | Add/remove NFT tiers |
| `mint-reserved-nft` | `nft/MintReserved.s.sol` | Mint reserved NFTs |
| `set-discount` | `nft/SetDiscountPercent.s.sol` | Set tier discount |

### Cross-Chain (3)

| Command | Script | Description |
|---------|--------|-------------|
| `prepare` | `cross-chain/Prepare.s.sol` | Prepare cross-chain transfer |
| `claim` | `cross-chain/Claim.s.sol` | Claim bridged tokens |
| `deploy-suckers` | `cross-chain/DeploySuckers.s.sol` | Deploy sucker pair |

### Defifa (3)

| Command | Script | Description |
|---------|--------|-------------|
| `launch-game` | `defifa/LaunchGame.s.sol` | Launch prediction game |
| `submit-scorecard` | `defifa/SubmitScorecard.s.sol` | Submit outcome scorecard |
| `attest-scorecard` | `defifa/AttestScorecard.s.sol` | Attest to scorecard |

### Query (4)

| Command | Script | Description |
|---------|--------|-------------|
| `query-project` | `query/ProjectState.s.sol` | Full project state |
| `query-surplus` | `query/Surplus.s.sol` | Current surplus |
| `query-balance` | `query/TokenBalance.s.sol` | Token balances |
| `query-ruleset` | `query/CurrentRuleset.s.sol` | Active ruleset |

## Network Profiles

TOML files in `profiles/` with RPC URLs and deployed contract addresses per chain. The CLI loads the appropriate profile based on `--chain`.

## Script Pattern

Every script is parameterized via environment variables and extends `Base.s.sol`:

```solidity
contract Pay is Base {
    function run() public broadcast {
        uint256 projectId = vm.envUint("PROJECT_ID");
        address token = vm.envOr("TOKEN", JBConstants.NATIVE_TOKEN);
        uint256 amount = vm.envUint("AMOUNT");
        // ...
    }
}
```

**Conventions:**
- Operation params: `SCREAMING_SNAKE` (`PROJECT_ID`, `AMOUNT`)
- Protocol addresses: `JB_` prefix (`JB_DIRECTORY`, `JB_CONTROLLER`)
- Profiles supply the `JB_` addresses per chain

## License

MIT
