# ScreenVault

Tokenized registry for film screenplay ownership and decentralized adaptation rights management.

## Overview

ScreenVault is a Clarity smart contract built on the Stacks blockchain that enables screenwriters and content creators to register their screenplays as non-fungible tokens (NFTs), manage ownership, and grant or trade adaptation rights in a fully decentralized and transparent manner. The contract provides a comprehensive framework for managing intellectual property rights in the film and television industry.

## Features

- **NFT-Based Screenplay Registration**: Register screenplays as unique NFTs with comprehensive metadata including title, author, IPFS hash for content storage, and genre classification
- **Ownership Management**: Transfer screenplay ownership between parties with built-in ownership verification
- **Granular Rights Management**: Grant, revoke, and transfer specific adaptation rights (film, TV series, streaming, theatrical, documentary, animation, remake, sequel, prequel, adaptation)
- **Flexible Rights Configuration**: Set exclusive or non-exclusive rights with optional expiration dates
- **Rights Verification**: Query and verify active rights holders with automatic expiration checking
- **Decentralized Content Storage**: Integration with IPFS for storing screenplay content off-chain
- **Transparent History**: All ownership transfers and rights grants are recorded on-chain with block height timestamps
- **Secondary Rights Market**: Rights holders can transfer their adaptation rights to other parties

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Version**: 1.0.0

### Contract Architecture

#### NFT Definition
- Non-fungible token named `screenplay` with uint identifier

#### Data Structures

**Screenplay Metadata**
- `title`: ASCII string (max 100 characters)
- `author`: Principal (original creator)
- `registration-date`: Block height at registration
- `ipfs-hash`: ASCII string (max 100 characters)
- `genre`: ASCII string (max 50 characters)

**Adaptation Rights**
- `screenplay-id`: Screenplay identifier
- `rights-type`: ASCII string (max 30 characters)
- `granted-to`: Principal (rights holder)
- `granted-date`: Block height when granted
- `expiry-date`: Optional block height for expiration
- `exclusive`: Boolean flag for exclusivity

**Available Rights Types**
Each screenplay supports up to 10 different rights types:
- film
- tv-series
- streaming
- theatrical
- documentary
- animation
- remake
- sequel
- prequel
- adaptation

#### Error Codes
- `u100`: Owner-only operation
- `u101`: Screenplay not found
- `u102`: Screenplay already exists
- `u103`: Not screenplay owner
- `u104`: Invalid rights type
- `u105`: Rights already granted
- `u106`: Rights not granted
- `u107`: Unauthorized operation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v18 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ScreenVault
```

2. Install dependencies:
```bash
cd ScreenVault_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Register a New Screenplay

```clarity
(contract-call? .ScreenVault register-screenplay
    "The Last Frame"
    "QmXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxXxX"
    "thriller")
```

**Parameters:**
- `title`: The screenplay title
- `ipfs-hash`: IPFS content identifier for the screenplay file
- `genre`: Genre classification

**Returns:** `(ok uint)` with the new screenplay ID

### Transfer Screenplay Ownership

```clarity
(contract-call? .ScreenVault transfer-screenplay
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Parameters:**
- `screenplay-id`: The ID of the screenplay to transfer
- `recipient`: Principal address of the new owner

**Returns:** `(ok true)` on success

### Grant Adaptation Rights

```clarity
(contract-call? .ScreenVault grant-adaptation-rights
    u1
    "film"
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    (some u52560)
    true)
```

**Parameters:**
- `screenplay-id`: The screenplay ID
- `rights-type`: Type of rights to grant (e.g., "film", "tv-series")
- `grantee`: Principal address receiving the rights
- `expiry-date`: Optional block height for expiration (use `none` for perpetual)
- `exclusive`: Boolean indicating if rights are exclusive

**Returns:** `(ok true)` on success

### Revoke Adaptation Rights

```clarity
(contract-call? .ScreenVault revoke-adaptation-rights
    u1
    "film")
```

**Parameters:**
- `screenplay-id`: The screenplay ID
- `rights-type`: Type of rights to revoke

**Returns:** `(ok true)` on success

### Transfer Adaptation Rights

```clarity
(contract-call? .ScreenVault transfer-adaptation-rights
    u1
    "streaming"
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    (some u78840))
```

**Parameters:**
- `screenplay-id`: The screenplay ID
- `rights-type`: Type of rights to transfer
- `new-grantee`: Principal address of the new rights holder
- `new-expiry`: Optional new expiration date

**Returns:** `(ok true)` on success

### Query Screenplay Metadata

```clarity
(contract-call? .ScreenVault get-screenplay-metadata u1)
```

**Returns:** Optional tuple with screenplay details

### Check Rights Status

```clarity
(contract-call? .ScreenVault are-rights-active u1 "film")
```

**Returns:** `(ok bool)` indicating if rights are currently active (not expired)

### Verify Rights Holder

```clarity
(contract-call? .ScreenVault verify-rights-holder
    u1
    "film"
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:** `(ok bool)` confirming if the address holds the specified rights

## Contract Functions Documentation

### Public Functions

#### register-screenplay
Registers a new screenplay as an NFT and stores its metadata.

**Access:** Any user
**State Changes:** Mints NFT, creates metadata entry, increments nonce
**Events:** NFT mint

#### transfer-screenplay
Transfers screenplay ownership from current owner to recipient.

**Access:** Current screenplay owner only
**State Changes:** NFT ownership transfer
**Events:** NFT transfer

#### grant-adaptation-rights
Grants specific adaptation rights to a third party.

**Access:** Current screenplay owner only
**State Changes:** Creates adaptation rights entry
**Requirements:** Rights must not already be granted

#### revoke-adaptation-rights
Revokes previously granted adaptation rights.

**Access:** Current screenplay owner only
**State Changes:** Deletes adaptation rights entry
**Requirements:** Rights must exist

#### transfer-adaptation-rights
Transfers adaptation rights from current holder to new party.

**Access:** Current rights holder only
**State Changes:** Updates adaptation rights grantee and dates
**Requirements:** Sender must be current rights holder

### Read-Only Functions

#### get-screenplay-metadata
Returns complete metadata for a screenplay.

**Parameters:** `screenplay-id`
**Returns:** Optional tuple with title, author, registration-date, ipfs-hash, genre

#### get-screenplay-owner
Returns the current owner of a screenplay NFT.

**Parameters:** `screenplay-id`
**Returns:** Optional principal address

#### get-adaptation-rights
Returns adaptation rights information for a specific rights type.

**Parameters:** `screenplay-id`, `rights-type`
**Returns:** Optional tuple with granted-to, granted-date, expiry-date, exclusive

#### are-rights-active
Checks if adaptation rights are currently active (not expired).

**Parameters:** `screenplay-id`, `rights-type`
**Returns:** Boolean indicating active status

#### get-screenplay-count
Returns the total number of registered screenplays.

**Returns:** Current screenplay ID nonce value

#### get-available-rights-types
Returns the list of available rights types for a screenplay.

**Parameters:** `screenplay-id`
**Returns:** Optional list of rights type strings

#### verify-rights-holder
Verifies if a specific address holds certain adaptation rights.

**Parameters:** `screenplay-id`, `rights-type`, `address`
**Returns:** Boolean confirmation

## Deployment Guide

### Local Deployment (Testnet)

1. Configure Clarinet.toml with your contract details:
```toml
[project]
name = "ScreenVault"

[contracts.ScreenVault]
path = "contracts/ScreenVault.clar"
```

2. Check contract syntax:
```bash
clarinet check
```

3. Test in console:
```bash
clarinet console
```

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Prepare deployment account with sufficient STX for fees
3. Update network configuration for mainnet
4. Deploy using Clarinet or Stacks CLI:
```bash
clarinet deploy --mainnet
```

5. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

1. Record contract address for frontend integration
2. Verify all public functions are accessible
3. Test critical functions with small transactions
4. Update documentation with deployed contract address
5. Set up monitoring for contract interactions

## Security Notes

### Access Control
- Only screenplay owners can transfer ownership
- Only screenplay owners can grant or revoke adaptation rights
- Only current rights holders can transfer their adaptation rights
- All ownership checks use the NFT ownership system

### Data Integrity
- Screenplay IDs are sequential and cannot be duplicated
- Rights cannot be granted twice for the same screenplay-rights combination
- Ownership verification is performed before any state-changing operation
- Block height timestamps provide immutable temporal records

### Best Practices

1. **IPFS Content**: Store screenplay content on IPFS and only store the hash on-chain to minimize costs and maintain privacy
2. **Rights Expiration**: Use block heights for expiration dates; calculate approximate dates based on average block time (10 minutes on Stacks)
3. **Rights Types**: Ensure rights-type strings match exactly when querying or managing rights (case-sensitive)
4. **Exclusive Rights**: When granting exclusive rights, verify no conflicting rights exist off-chain before transaction
5. **Rights Transfer**: Only rights holders can transfer their rights; screenplay owners cannot override this without revocation
6. **Testing**: Always test transactions on testnet before mainnet deployment
7. **Gas Estimation**: Complex operations may require higher transaction fees; estimate costs appropriately

### Known Limitations

- Maximum of 10 different rights types per screenplay (contract constant)
- String lengths are limited (title: 100, ipfs-hash: 100, genre: 50, rights-type: 30)
- Rights cannot be partially transferred (all or nothing per rights type)
- No built-in royalty or payment mechanisms (implement separately if needed)
- Expiration dates are based on block height, not calendar time

### Auditing Recommendations

Before production use, consider:
- Third-party smart contract audit
- Comprehensive test coverage (unit, integration, edge cases)
- Stress testing with high transaction volumes
- Review of access control patterns
- Verification of NFT standard compliance

## License

This project is provided as-is for educational and commercial use. Review and comply with applicable intellectual property laws in your jurisdiction when using this contract for real-world applications.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices when submitting pull requests.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.
