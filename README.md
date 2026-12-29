# Forlica Foundry Project

Built for [Fortitude](https://fortitude.grexie.com) using [`foundry-fortitude`](https://github.com/grexie/foundry-fortitude) and `forc`.

## Quickstart

```bash
# Build Forlica (.for) contracts into WASI Preview 2 (.wasm) artifacts
forge build

# Run native Forlica tests & fuzzing with Fortitude cheatcodes
forge test --network fortitude

# Format .for files
forge fmt

# Start a local Fortitude simulation devnet (exposes `"simulation": true` in `/status`)
anvil --network fortitude

# Deploy to Maranaia Testnet (Chain 4314)
# Pass `--leaf-index <N>` (or omit to auto-discover via `fort scan`)
forge create src/Counter.for:Counter \
  --network fortitude \
  --rpc-url maranaia \
  --wallet deployer \
  --fortitude.storage slots \
  --broadcast \
  --constructor-args 42

# Verify source on Fortscan
forge verify-contract fort1... src/Counter.for:Counter \
  --network fortitude \
  --rpc-url maranaia
```
