# Lottery Smart Contract

## Overview
This is a minimal lottery smart contract built for a technical assessment.

Users can place bets by sending ETH. The result is determined using blockhash-based randomness.

## Features
- Place bets with ETH
- Store bet details (player, amount, block number)
- Resolve bets using blockhash
- Prevent double claims
- Handles blockhash 256-block limitation

## How it works
1. User calls `placeBet()` with ETH
2. Contract stores bet details
3. After at least 1 block, user calls `resolveBet()`
4. Contract uses `blockhash(blockNumber + 1)` to generate randomness
5. If condition is met, user wins 2x reward

## Design Decisions
- Kept implementation simple and readable
- Used blockhash for pseudo-randomness
- Added checks to avoid expired blockhash
- Used direct transfer with safety checks

## Limitations
- Blockhash is not truly random and can be manipulated in edge cases
- Not suitable for production use

## Future Improvements
- Use Chainlink VRF for secure randomness
- Add multiple players per round
- Improve reward distribution logic