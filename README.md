# Forlica Foundry Project

Built for [Fortitude](https://fortitude.grexie.com) (`v0.9.5`, Protocol `V18`) using [`foundry-fortitude`](https://github.com/grexie/foundry-fortitude) and `forc` (`^0.9.5`).

Includes starter examples for native `tag40` (`ft1...` Base36), `bytes40`, `address`, `expectRevert`, `FIP-115` Mode A custody, `FIP-117` deferred execution, and `FIP-118` (`forts3:` / `ML-KEM-1024`). Pin `compiler_sha256` in `foundry.toml` for reproducible Fortscan verification.

## Quickstart

```bash
# Build Forlica (.for) contracts into WASI Preview 2 (.wasm) artifacts
forge build

# Run native Forlica tests & fuzzing with Fortitude cheatcodes (FIP-115, FIP-117, expectRevert)
forge test --network fortitude

# Format .for files
forge fmt

# Start a local Fortitude simulation devnet (Protocol V18, `"simulation": true` in `/status`)
anvil --network fortitude

# Deploy to Maranaia Testnet (Chain 4314, v0.9.5 genesis c75bd28546165c461e1d2d49f44cfd314a4e84cbd72f27852d20c3012bd5f5c7)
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
