# nana-cli-v6 — Architecture

## Purpose

Command-line interface and development tooling for Juicebox V6. Provides Foundry scripts for common protocol operations (pay, cash out, deploy, query), chain-specific profiles, MCP server tools for AI integration, and Claude Code skills for developer workflows.

## Directory Map

```
├── cli/
│   └── jb                    — Shell CLI entry point
├── script/
│   ├── Base.s.sol            — Base script with common setup
│   ├── core/                 — Core protocol operations
│   │   ├── Pay.s.sol         — Pay a project
│   │   ├── CashOut.s.sol     — Cash out tokens
│   │   ├── SendPayouts.s.sol — Distribute payouts
│   │   ├── MintTokens.s.sol  — Mint project tokens
│   │   ├── BurnTokens.s.sol  — Burn project tokens
│   │   ├── LaunchProject.s.sol    — Launch a new project
│   │   ├── QueueRuleset.s.sol     — Queue a new ruleset
│   │   ├── ClaimTokens.s.sol      — Claim ERC-20 tokens
│   │   ├── AddToBalance.s.sol     — Add to project balance
│   │   ├── UseAllowance.s.sol     — Use surplus allowance
│   │   ├── SetPermissions.s.sol   — Set operator permissions
│   │   ├── SetSplits.s.sol        — Configure splits
│   │   ├── SendReservedTokens.s.sol — Distribute reserved tokens
│   │   └── ProcessHeldFees.s.sol  — Process held fees
│   ├── revnet/               — Revnet operations
│   │   ├── DeployRevnet.s.sol     — Deploy a revnet
│   │   ├── BorrowFrom.s.sol       — Borrow from REVLoans
│   │   ├── RepayLoan.s.sol        — Repay a loan
│   │   └── ReallocateCollateral.s.sol — Reallocate loan collateral
│   ├── query/                — Read-only queries
│   │   ├── ProjectState.s.sol     — Full project state dump
│   │   ├── CurrentRuleset.s.sol   — Current ruleset info
│   │   ├── Surplus.s.sol          — Project surplus
│   │   └── TokenBalance.s.sol     — Token balance query
│   ├── cross-chain/          — Cross-chain operations
│   │   ├── DeploySuckers.s.sol    — Deploy sucker contracts
│   │   ├── Prepare.s.sol          — Prepare cross-chain transfer
│   │   └── Claim.s.sol            — Claim bridged tokens
│   ├── nft/                  — NFT tier operations
│   │   ├── AdjustTiers.s.sol      — Add/remove NFT tiers
│   │   ├── MintReserved.s.sol     — Mint reserved NFTs
│   │   └── SetDiscountPercent.s.sol — Set tier discount percent
│   └── defifa/               — Defifa game operations
│       ├── LaunchGame.s.sol       — Launch a Defifa game
│       ├── SubmitScorecard.s.sol  — Submit game scorecard
│       └── AttestScorecard.s.sol  — Attest to a scorecard
├── profiles/                 — Chain-specific Foundry profiles
│   ├── ethereum.toml
│   ├── optimism.toml
│   ├── base.toml
│   ├── arbitrum.toml
│   └── local.toml
├── mcp/                      — MCP server tools for AI integration
└── skills/                   — Claude Code skills for developer workflows
```

## Usage Pattern

```bash
# Pay a project on Ethereum mainnet
forge script script/core/Pay.s.sol --rpc-url ethereum --broadcast

# Query project state
forge script script/query/ProjectState.s.sol --rpc-url base

# Deploy a revnet
forge script script/revnet/DeployRevnet.s.sol --rpc-url optimism --broadcast
```

## Dependencies
- All V6 ecosystem packages (core, 721-hook, buyback-hook, router-terminal, suckers, ownable, permission-ids, revnet-core, croptop-core, banny-retail, defifa)
- External: OpenZeppelin, Chainlink, Uniswap (Permit2, V3, V4), PRB Math, Solady
