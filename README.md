# Hedera Multicall3 (Foundry example)

This is a minimal Foundry project that demonstrates using [Multicall3](https://github.com/mds1/multicall3) on Hedera (Previewnet/Testnet) from a script.

What this does:

- Resolves Multicall3 to either:
  - The `MULTICALL3_ADDRESS` provided via environment variable, or
  - The canonical address `0xcA11bde05977b3631167028862bE2a173976CA11`.
- It DOES NOT deploy Multicall3. If no code is found at the resolved address, the script reverts with: `Multicall3 not found at resolved address`.
- Reads chainId, block number, timestamp, and demonstrates an `aggregate3` call.

## Prerequisites

- Foundry: https://book.getfoundry.sh/getting-started/installation
  - Install with: `curl -L https://foundry.paradigm.xyz | bash` then `foundryup`

## Setup

1. Install dependencies:

   ```bash
   forge install foundry-rs/forge-std
   ```

2. Create a `.env` from the example:

   ```bash
   cp .env.example .env
   ```

3. Set your Hedera RPC (Previewnet or Testnet) in `.env`:

   - Hedera Previewnet public JSON-RPC (HashIO): `https://previewnet.hashio.io/api`
   - Hedera Testnet public JSON-RPC (HashIO): `https://testnet.hashio.io/api`
   - Optionally set `MULTICALL3_ADDRESS` to a known deployment. If unset, the script uses the canonical CA11 address.

   Example `.env`:

   ```bash
   # Choose one
   HEDERA_RPC_URL=https://previewnet.hashio.io/api
   # HEDERA_RPC_URL=https://testnet.hashio.io/api

   # Optional: override the Multicall3 address
   # MULTICALL3_ADDRESS=0x...
   ```

   Then, do:

   ```bash
   source .env
   ```

## Running

- Dry run (read-only), using Hedera Previewnet RPC:

  ```bash
  forge script script/UseMulticall.s.sol:UseMulticall --rpc-url hedera_network -vvvv
  ```

Notes:

- The script will revert if Multicall3 is not deployed at the resolved address. There is no deployment path.
- No `--broadcast` is needed or supported here.

## What you'll see

- The script prints:
  - Resolved Multicall3 address
  - Chain ID (Previewnet should report `297`, Testnet `296`)
  - Current block number
  - Current block timestamp
  - Your EOA balance (in wei-style units) via `aggregate3`
  - Block number again via `aggregate3`

## Project structure

- `script/UseMulticall.s.sol` – main script demonstrating Multicall3 usage
- `foundry.toml` – Foundry configuration, with a named RPC endpoint for Hedera Previewnet
- `remappings.txt` – remappings for `forge-std` and `multicall3`
- `.env.example` – environment variables template
- `.gitignore` – ignore common Foundry artifacts

## Troubleshooting

- If you see `Multicall3 not found at resolved address`:

  - Ensure the canonical address is actually deployed on your target network, or
  - Provide a `MULTICALL3_ADDRESS` in `.env` that points to a valid deployment.

- For other failures:
  - Ensure your RPC URL is correct and reachable.
  - Re-run with `-vvvv` for verbose logs.
