---
name: jb-cli
description: Execute Juicebox V6 protocol operations. Use when the user wants to pay a project, deploy a revnet, cash out tokens, manage rulesets, bridge cross-chain, or query protocol state.
---

# Juicebox V6 CLI

Execute Juicebox V6 protocol operations via Forge scripts.

## Available MCP Tools

All tools accept `chain` (default: "ethereum") and `broadcast` (default: false).

### Core Operations
| Tool | Description | Required Params |
|------|------------|----------------|
| jb_pay | Pay a project | projectId, amount |
| jb_cashout | Cash out tokens | projectId, cashOutCount |
| jb_send_payouts | Distribute payouts | projectId, amount, currency |
| jb_use_allowance | Withdraw surplus | projectId, amount, currency |
| jb_add_to_balance | Add funds (no mint) | projectId, amount |
| jb_launch_project | Launch project | owner, projectUri, configPath |
| jb_queue_ruleset | Queue ruleset | projectId, configPath |
| jb_mint_tokens | Owner mint | projectId, tokenCount, beneficiary |
| jb_burn_tokens | Burn tokens | projectId, tokenCount |
| jb_claim_tokens | Credits to ERC-20 | projectId, amount |
| jb_set_permissions | Grant permissions | operator, projectId, permissionIds |
| jb_send_reserved_tokens | Distribute reserved | projectId |

### Revnet
| Tool | Description | Required Params |
|------|------------|----------------|
| jb_deploy_revnet | Deploy revnet | revnetId, configPath |
| jb_borrow | Take loan | revnetId, collateralCount |
| jb_repay_loan | Repay loan | loanId |
| jb_reallocate_collateral | Move collateral | loanId, collateralCountToTransfer, revnetId |

### Query
| Tool | Description | Required Params |
|------|------------|----------------|
| jb_query_project | Full project state | projectId |
| jb_query_surplus | Current surplus | projectId |
| jb_query_balance | Token balances | projectId, holder |
| jb_query_ruleset | Active ruleset | projectId |

## Conventions
- Amounts in wei (e.g., "1000000000000000000" for 1 ETH)
- Token address `0xEeEeEeEeEeEeEeEeEeEeEeEeEeEeEeEeEeEeEeEe` = native ETH
- broadcast=false (default) simulates; broadcast=true sends real transaction
- Complex configs (rulesets, splits, tiers) passed via JSON file path in configPath

## Permission IDs
ROOT=1, QUEUE_RULESETS=2, MINT_TOKENS=3, BURN_TOKENS=4, SET_TERMINALS=5,
SET_CONTROLLER=6, SET_SPLIT_GROUPS=7, SET_PROJECT_URI=8, SET_TOKEN=9,
SEND_PAYOUTS=10, ADD_PRICE_FEED=11, USE_ALLOWANCE=12, CASH_OUT_TOKENS=13,
SEND_RESERVED_TOKENS=14, TRANSFER_CREDITS=15
