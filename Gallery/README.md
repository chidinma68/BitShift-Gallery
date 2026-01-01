# BitShift Gallery 

A dynamic NFT platform on Stacks where digital art evolves based on Bitcoin blockchain events. NFTs aren't static - they shift, transform, and evolve over time, creating living digital collectibles.

## Overview

BitShift Gallery introduces a new paradigm for NFTs on the Stacks blockchain. Each NFT can evolve through "shifts" - metadata changes triggered by blockchain events, Bitcoin price movements, or time-based conditions. Artists and collectors experience art that grows and transforms, with each shift tracked on-chain.

## Features

###  Dynamic NFTs
- NFT metadata evolves based on customizable rules
- Track shift history and evolution tiers
- Artist-controlled transformation logic

###  Built-in Marketplace
- List and trade dynamic NFTs
- Platform fee system (default 2.5%)
- Automatic royalty distribution

###  Evolution Tracking
- Monitor shift count for each NFT
- Evolution tiers (Bronze, Silver, Gold, Diamond)
- Historical shift data stored on-chain

###  Customizable Rules
- Set shift intervals (time-based)
- Configure price thresholds (Bitcoin price changes)
- Enable/disable dynamic behavior per NFT

## Smart Contract Functions

### Minting
```clarity
(mint (name (string-ascii 64)) (uri (string-ascii 256)))
```
Mint a new dynamic NFT with initial metadata.

### Marketplace
```clarity
(list-for-sale (token-id uint) (price uint))
(unlist-from-sale (token-id uint))
(purchase (token-id uint))
```
List, unlist, and purchase NFTs on the integrated marketplace.

### Dynamic Updates
```clarity
(trigger-shift (token-id uint) (new-uri (string-ascii 256)))
(update-dynamic-rules (token-id uint) (shift-interval uint) (price-threshold uint) (enabled bool))
```
Trigger metadata shifts and configure evolution rules.

### Read-Only Functions
```clarity
(get-token-metadata (token-id uint))
(get-listing (token-id uint))
(get-owner (token-id uint))
(calculate-fee (price uint))
```
Query NFT data, listings, and marketplace information.

## Evolution Tiers

NFTs progress through tiers based on shift count:
- **Tier 0**: Genesis (0 shifts)
- **Tier 1**: Bronze (1-4 shifts)
- **Tier 2**: Silver (5-9 shifts)
- **Tier 3**: Gold (10+ shifts)

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testnet/mainnet deployment
- Node.js for testing and deployment scripts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/chidinma68/BitShift-Gallery.git
cd bitshift-gallery
```

2. Install Clarinet (if not already installed):
```bash
brew install clarinet
```

3. Check the contract syntax:
```bash
clarinet check
```

### Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage Examples

### Minting an NFT
```clarity
(contract-call? .bitshift-gallery mint "Cosmic Shift #1" "ipfs://QmExample123")
```

### Listing for Sale
```clarity
(contract-call? .bitshift-gallery list-for-sale u1 u1000000) ;; 1 STX
```

### Triggering a Shift
```clarity
(contract-call? .bitshift-gallery trigger-shift u1 "ipfs://QmNewState456")
```

## Architecture

### Contract Structure
- **NFT Core**: SIP-009 compliant NFT implementation
- **Metadata System**: On-chain metadata with evolution tracking
- **Marketplace**: Integrated buying/selling functionality
- **Dynamic Rules**: Per-token configuration for shifts

### Data Maps
- `token-metadata`: Stores NFT information and shift history
- `marketplace-listings`: Active marketplace listings
- `dynamic-rules`: Per-token evolution parameters

## Security Considerations

- Owner-only functions protected with assertions
- Price mismatch prevention in marketplace
- Input validation on metadata updates
- Reentrancy protection through proper STX transfers

## Roadmap

- [ ] Oracle integration for Bitcoin price feeds
- [ ] Automated shift triggers via external services
- [ ] Rarity scoring based on evolution patterns
- [ ] Collaborative NFTs with multi-artist shifts
- [ ] Layer 2 integration for gasless shifts