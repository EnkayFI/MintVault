# MintVault 🏦

A decentralized platform for creating and trading collectible digital assets NFTs on the Stacks blockchain.

## Overview

MintVault enables collectors and designers to collaborate in creating unique, high-value digital collectibles. Designers can register asset creation blueprints, while collectors can use these blueprints to mint distinctive NFTs with customizable parameters and revenue sharing structures.

## Features

### 💎 Core Functionality
- **Collectible Asset Creation**: Create unique digital assets using registered blueprints
- **NFT Minting**: Mint collectibles as SIP-009 compliant NFTs
- **Revenue Sharing**: Set custom revenue sharing rates for collectors (up to 10%)
- **Blueprint Registry**: Designers can register and monetize their asset creation blueprints

### 📊 Vault Management
- **Mint Statistics**: Track blueprint usage and collector activity
- **Fee Management**: Vault service fee system with adjustable rates
- **Supply Control**: Configurable maximum collectible collection size
- **Access Control**: Toggle blueprint availability

## Smart Contract Functions

### Public Functions

#### Collector Functions
- `mint-collectible(blueprint-id, mint-parameters, metadata-link, collector-revenue-percentage)` - Mint a new digital collectible
- `transfer-collectible(collectible-id, sender, recipient)` - Transfer ownership of a collectible

#### Designer Functions  
- `register-asset-blueprint(blueprint-id, blueprint-name, blueprint-info, mint-price)` - Register a new asset creation blueprint
- `toggle-blueprint-availability(blueprint-id)` - Enable/disable your registered blueprint

#### Admin Functions
- `update-vault-service-fee(new-fee)` - Update vault service fee rate (max 20%)
- `toggle-blueprint-availability(blueprint-id)` - Admin override for blueprint status

### Read-Only Functions

#### Collectible Information
- `get-collectible-holder(collectible-id)` - Get the owner of a collectible
- `get-collectible-metadata-link(collectible-id)` - Get the metadata link for a collectible  
- `get-collectible-details(collectible-id)` - Get comprehensive collectible information
- `get-latest-collectible-id()` - Get the most recently minted collectible ID

#### Statistics & Analytics
- `get-collector-item-count(collector)` - Get total items collected by an address
- `get-blueprint-mint-stats(blueprint-id)` - Get mint count for a blueprint
- `get-vault-analytics()` - Get overall vault statistics

#### Blueprint Registry
- `get-asset-blueprint(blueprint-id)` - Get details about a registered blueprint

## Usage Examples

### Registering an Asset Blueprint

```clarity
(contract-call? .mintvault register-asset-blueprint 
    "legendary-sword-v1" 
    "Legendary Swords" 
    "Creates rare legendary sword collectibles with unique attributes" 
    u5000000) ;; 5 STX mint price
```

### Minting a Collectible

```clarity
(contract-call? .mintvault mint-collectible 
    "legendary-sword-v1" 
    u98765 ;; Mint parameters
    "ipfs://QmCollectible..." ;; Metadata link
    u800) ;; 8% revenue share
```

## Fee Structure

- **Vault Service Fee**: 5% of blueprint costs (adjustable up to 20%)
- **Collector Revenue Share**: Up to 10% set by the collector
- **Blueprint Costs**: Set by asset designers

## Data Storage

### Collectible Data
- Metadata link and mint parameters
- Blueprint used for creation
- Original owner and revenue sharing rates
- Mint parameters for uniqueness

### Blueprint Registry
- Designer information and contact
- Blueprint name and description
- Pricing structure and availability status
- Mint statistics and history

## Security Features

- **Access Control**: Only authorized users can perform sensitive operations
- **Input Validation**: All parameters are validated before processing
- **Supply Limits**: Configurable maximum collection size prevents unlimited minting
- **Fee Caps**: Maximum limits on vault fees and revenue sharing rates

## Architecture

### Blueprint System
Blueprints define the asset creation methods that generate unique collectibles. Each blueprint:
- Has a unique identifier and designer
- Defines mint costs and availability
- Tracks mint statistics and history
- Can be toggled on/off by designer or admin

### Collectible Minting Flow
1. Collector selects a blueprint and provides mint parameters
2. Payment is processed (blueprint cost split between designer and vault)
3. NFT is minted with unique collectible ID
4. Metadata is stored linking collectible to blueprint and parameters
5. Statistics are updated for tracking purposes

## Collectible Categories

MintVault supports various types of digital collectibles:
- **Gaming Assets**: Weapons, armor, characters
- **Digital Art**: Unique artworks and illustrations
- **Trading Cards**: Sports cards, fantasy cards
- **Virtual Items**: Avatars, accessories, decorations
- **Utility Tokens**: Access passes, memberships

## Contributing

We welcome contributions! 