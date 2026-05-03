# NFT Dutch Auction

## What it does
A single smart contract that combines ERC721 NFT minting 
with a declining price auction. First buyer gets the NFT 
minted directly to their wallet.

## How it works
- Price starts high and drops every minute
- First person to call buy() at current price wins
- NFT is minted instantly on purchase
- Excess ETH automatically refunded
- Owner withdraws sale proceeds after auction ends

## Functions
- getCurrentPrice() — view current price anytime
- buy() — pay current price, receive NFT instantly
- withdraw() — owner collects ETH after sale
- tokenURI(id) — returns NFT metadata URL
- ownerOf(id) — check who owns a token

## Deploy params
- startingPrice: starting price in wei
- floorPrice: minimum price in wei  
- dropRate: wei dropped per minute
- duration: auction length in seconds

## Live Deployment (Sepolia)
0x1a367DeFf248022845Dd5edC696C64AC85F396c8
https://sepolia.etherscan.io/address/0x1a367DeFf248022845Dd5edC696C64AC85F396c8

## Security
- CEI pattern on all ETH transfers
- Single buyer enforced by sold flag
- Excess ETH automatically refunded