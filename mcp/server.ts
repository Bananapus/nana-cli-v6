#!/usr/bin/env node

import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { z } from "zod";
import { execSync } from "child_process";
import { readFileSync } from "fs";
import { join, dirname } from "path";
import { fileURLToPath } from "url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = join(__dirname, "..");
const PROFILES_DIR = join(ROOT, "profiles");

function loadProfile(chain: string): Record<string, string> {
    const content = readFileSync(join(PROFILES_DIR, `${chain}.toml`), "utf-8");
    const env: Record<string, string> = {};
    let inContracts = false;
    for (const line of content.split("\n")) {
        if (line.trim() === "[contracts]") {
            inContracts = true;
            continue;
        }
        if (line.startsWith("[")) {
            inContracts = false;
            continue;
        }
        if (inContracts) {
            const match = line.match(/^(\w+)\s*=\s*"(.+)"/);
            if (match) env[match[1]] = match[2];
        }
        const rpcMatch = line.match(/^rpc_url\s*=\s*"(.+)"/);
        if (rpcMatch) env._RPC_URL = rpcMatch[1];
    }
    return env;
}

function runForge(
    script: string,
    envVars: Record<string, string>,
    chain: string,
    broadcast: boolean,
): string {
    const profile = loadProfile(chain);
    const rpcUrl =
        envVars.RPC_URL || profile._RPC_URL || "http://localhost:8545";
    const env = { ...process.env, ...profile, ...envVars };
    const cmd = [
        "forge",
        "script",
        join(ROOT, "script", script),
        "--rpc-url",
        rpcUrl,
        ...(broadcast ? ["--broadcast"] : []),
    ].join(" ");
    try {
        return execSync(cmd, {
            cwd: ROOT,
            env: env as NodeJS.ProcessEnv,
            encoding: "utf-8",
            timeout: 120_000,
        });
    } catch (e: unknown) {
        const err = e as { stderr?: string; message?: string };
        return `Error: ${err.stderr || err.message}`;
    }
}

interface ParamDef {
    env: string;
    required?: boolean;
    desc: string;
}

interface ToolDef {
    name: string;
    description: string;
    script: string;
    params: Record<string, ParamDef>;
}

const TOOLS: ToolDef[] = [
    {
        name: "jb_pay",
        description: "Pay a Juicebox project",
        script: "core/Pay.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            amount: {
                env: "AMOUNT",
                required: true,
                desc: "Amount in wei",
            },
            token: {
                env: "TOKEN",
                desc: "Token address (default: ETH)",
            },
            beneficiary: {
                env: "BENEFICIARY",
                desc: "Token recipient",
            },
            minTokens: {
                env: "MIN_TOKENS",
                desc: "Min tokens received (default: 0)",
            },
            memo: { env: "MEMO", desc: "Payment memo" },
        },
    },
    {
        name: "jb_cashout",
        description: "Cash out project tokens",
        script: "core/CashOut.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            cashOutCount: {
                env: "CASH_OUT_COUNT",
                required: true,
                desc: "Number of tokens to cash out",
            },
            token: {
                env: "TOKEN",
                desc: "Token to reclaim (default: ETH)",
            },
            beneficiary: {
                env: "BENEFICIARY",
                desc: "Reclaim recipient",
            },
            minReclaimed: {
                env: "MIN_RECLAIMED",
                desc: "Minimum reclaim amount",
            },
        },
    },
    {
        name: "jb_send_payouts",
        description: "Distribute payouts to splits",
        script: "core/SendPayouts.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            amount: {
                env: "AMOUNT",
                required: true,
                desc: "Amount to distribute",
            },
            currency: {
                env: "CURRENCY",
                required: true,
                desc: "Currency (uint32)",
            },
            token: { env: "TOKEN", desc: "Token address" },
        },
    },
    {
        name: "jb_use_allowance",
        description: "Withdraw from surplus allowance",
        script: "core/UseAllowance.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            amount: {
                env: "AMOUNT",
                required: true,
                desc: "Amount to withdraw",
            },
            currency: {
                env: "CURRENCY",
                required: true,
                desc: "Currency (uint32)",
            },
            beneficiary: { env: "BENEFICIARY", desc: "Recipient address" },
        },
    },
    {
        name: "jb_add_to_balance",
        description: "Add funds to project without minting tokens",
        script: "core/AddToBalance.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            amount: {
                env: "AMOUNT",
                required: true,
                desc: "Amount in wei",
            },
            token: {
                env: "TOKEN",
                desc: "Token address (default: ETH)",
            },
        },
    },
    {
        name: "jb_launch_project",
        description: "Launch a new Juicebox project",
        script: "core/LaunchProject.s.sol",
        params: {
            owner: {
                env: "OWNER",
                required: true,
                desc: "Owner address",
            },
            projectUri: {
                env: "PROJECT_URI",
                required: true,
                desc: "Metadata URI",
            },
            configPath: {
                env: "CONFIG_PATH",
                required: true,
                desc: "Path to JSON config file",
            },
        },
    },
    {
        name: "jb_queue_ruleset",
        description: "Queue a new ruleset for a project",
        script: "core/QueueRuleset.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            configPath: {
                env: "CONFIG_PATH",
                required: true,
                desc: "Path to JSON config file",
            },
        },
    },
    {
        name: "jb_mint_tokens",
        description: "Mint project tokens (owner only)",
        script: "core/MintTokens.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            tokenCount: {
                env: "TOKEN_COUNT",
                required: true,
                desc: "Number of tokens to mint",
            },
            beneficiary: {
                env: "BENEFICIARY",
                required: true,
                desc: "Token recipient address",
            },
        },
    },
    {
        name: "jb_burn_tokens",
        description: "Burn project tokens",
        script: "core/BurnTokens.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            tokenCount: {
                env: "TOKEN_COUNT",
                required: true,
                desc: "Number of tokens to burn",
            },
        },
    },
    {
        name: "jb_claim_tokens",
        description: "Convert credit balance to ERC-20 tokens",
        script: "core/ClaimTokens.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            amount: {
                env: "AMOUNT",
                required: true,
                desc: "Credits to claim as ERC-20",
            },
        },
    },
    {
        name: "jb_set_permissions",
        description: "Grant operator permissions",
        script: "core/SetPermissions.s.sol",
        params: {
            operator: {
                env: "OPERATOR",
                required: true,
                desc: "Operator address",
            },
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project scope",
            },
            permissionIds: {
                env: "PERMISSION_IDS",
                required: true,
                desc: "Comma-separated permission IDs",
            },
        },
    },
    {
        name: "jb_send_reserved_tokens",
        description: "Distribute pending reserved tokens to splits",
        script: "core/SendReservedTokens.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
        },
    },
    {
        name: "jb_deploy_revnet",
        description: "Deploy a new revnet (revenue network)",
        script: "revnet/DeployRevnet.s.sol",
        params: {
            revnetId: {
                env: "REVNET_ID",
                required: true,
                desc: "Revnet ID (0 for auto-assign)",
            },
            configPath: {
                env: "CONFIG_PATH",
                required: true,
                desc: "Path to JSON config file",
            },
        },
    },
    {
        name: "jb_borrow",
        description: "Borrow against revnet collateral",
        script: "revnet/BorrowFrom.s.sol",
        params: {
            revnetId: {
                env: "REVNET_ID",
                required: true,
                desc: "Revnet ID",
            },
            collateralCount: {
                env: "COLLATERAL_COUNT",
                required: true,
                desc: "Number of collateral tokens",
            },
            token: {
                env: "TOKEN",
                desc: "Token to borrow (default: ETH)",
            },
        },
    },
    {
        name: "jb_repay_loan",
        description: "Repay a revnet loan",
        script: "revnet/RepayLoan.s.sol",
        params: {
            loanId: {
                env: "LOAN_ID",
                required: true,
                desc: "Loan ID to repay",
            },
        },
    },
    {
        name: "jb_reallocate_collateral",
        description: "Move collateral between revnet loans",
        script: "revnet/ReallocateCollateral.s.sol",
        params: {
            loanId: {
                env: "LOAN_ID",
                required: true,
                desc: "Source loan ID",
            },
            collateralCountToTransfer: {
                env: "COLLATERAL_COUNT_TO_TRANSFER",
                required: true,
                desc: "Amount of collateral to move",
            },
            revnetId: {
                env: "REVNET_ID",
                required: true,
                desc: "Target revnet ID",
            },
        },
    },
    {
        name: "jb_query_project",
        description:
            "Query full project state (owner, ruleset, terminals, tokens, surplus)",
        script: "query/ProjectState.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
        },
    },
    {
        name: "jb_query_surplus",
        description: "Query current surplus for a project terminal",
        script: "query/Surplus.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            token: {
                env: "TOKEN",
                desc: "Token address (default: ETH)",
            },
        },
    },
    {
        name: "jb_query_balance",
        description: "Query token balances (credits + ERC-20) for a holder",
        script: "query/TokenBalance.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
            holder: {
                env: "HOLDER",
                required: true,
                desc: "Holder address",
            },
        },
    },
    {
        name: "jb_query_ruleset",
        description: "Query the active ruleset for a project",
        script: "query/CurrentRuleset.s.sol",
        params: {
            projectId: {
                env: "PROJECT_ID",
                required: true,
                desc: "Project ID",
            },
        },
    },
];

// Build and register tools on the MCP server.
const server = new McpServer({ name: "juicebox-v6", version: "0.0.1" });

for (const tool of TOOLS) {
    // Build a zod shape for this tool's parameters.
    const shape: Record<string, z.ZodTypeAny> = {
        chain: z.string().default("ethereum").describe("Network name (ethereum, optimism, arbitrum, base, local)"),
        broadcast: z
            .boolean()
            .default(false)
            .describe("If true, broadcast the transaction on-chain. Default is dry-run."),
    };
    for (const [key, param] of Object.entries(tool.params)) {
        shape[key] = param.required
            ? z.string().describe(param.desc)
            : z.string().optional().describe(param.desc);
    }

    server.tool(
        tool.name,
        tool.description,
        shape,
        async (args: Record<string, unknown>) => {
            const envVars: Record<string, string> = {};
            for (const [key, param] of Object.entries(tool.params)) {
                const val = args[key];
                if (val !== undefined && val !== null) {
                    envVars[param.env] = String(val);
                }
            }
            const chain = typeof args.chain === "string" ? args.chain : "ethereum";
            const broadcast = typeof args.broadcast === "boolean" ? args.broadcast : false;
            const output = runForge(tool.script, envVars, chain, broadcast);
            return { content: [{ type: "text" as const, text: output }] };
        },
    );
}

const transport = new StdioServerTransport();
await server.connect(transport);
