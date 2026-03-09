# nana-cli-v6 — Risks

## Trust Assumptions

1. **RPC Endpoints** — Scripts execute against configured RPC endpoints. A malicious or compromised RPC can return incorrect data or censor transactions.
2. **Private Key Management** — Broadcast scripts require a private key. Key exposure = fund loss.
3. **Deployment Artifacts** — Scripts read deployment addresses from other repos' published artifacts. Corrupted artifacts = wrong contract addresses.
4. **Chain Profiles** — Chain-specific configurations in `profiles/` must match the actual chain. Incorrect profiles can cause transactions on wrong chains.

## Known Risks

| Risk | Description | Mitigation |
|------|-------------|------------|
| Broadcast without simulation | `--broadcast` sends real transactions | Always `--dry-run` first; scripts default to simulation |
| Wrong chain | Profile mismatch could target wrong network | Chain ID validation in scripts |
| Stale deployment addresses | Deployment artifacts may not reflect latest deployments | Update dependencies before critical operations |
| Gas estimation | Complex multi-step operations may underestimate gas | Use `--gas-estimate-multiplier` flag |
| No optimizer | `optimizer = false` means larger bytecode, more gas for deployments | Acceptable for CLI scripts (not deployed contracts) |

## Privileged Roles

This repo contains no deployed contracts. Risk is limited to:
- Script operators who run broadcast transactions
- MCP server users who execute queries

## Security Notes

- Never commit private keys or `.env` files
- Use hardware wallets or safe signers for broadcast transactions
- Query scripts (script/query/) are read-only and safe to run freely
