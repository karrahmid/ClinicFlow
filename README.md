# ClinicFlow

A decentralized telehealth protocol built on the Stacks blockchain that tokenizes remote healthcare adoption, digital health platforms, and virtual care infrastructure through synthetic derivatives and incentive mechanisms.

## Overview

ClinicFlow is a smart contract protocol that enables healthcare providers to deliver virtual care services while earning rewards through a native token economy. The protocol features provider registration, telemedicine session management, reputation systems, and synthetic derivatives that track healthcare adoption metrics.

## Features

### Provider Management
- Healthcare provider registration with stake requirements
- Specialization tracking for different medical fields
- Reputation and rating system based on patient feedback
- Stake-based security model requiring 10 CLINIC tokens
- Provider deactivation with stake return mechanism

### Virtual Care Sessions
- Create telemedicine sessions between patients and providers
- Track session types, duration, and completion status
- Automated reward distribution upon session completion
- Patient rating and feedback system (1-5 scale)
- Comprehensive session history and analytics

### Synthetic Derivatives
- Create derivatives tracking healthcare adoption metrics
- Stake tokens in derivatives to participate in healthcare trends
- Performance index tracking for derivative valuation
- Total Value Locked (TVL) monitoring
- Flexible staking and unstaking mechanisms

### Token Economy
- SIP-010 compliant fungible token (CLINIC)
- 6 decimal precision for micro-transactions
- Provider rewards for completing sessions
- Creation fees for derivative instruments
- Staking requirements for network security

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Token Name**: ClinicFlow Token
- **Token Symbol**: CLINIC
- **Decimals**: 6

### Token Economics
- **Session Reward**: 1 CLINIC (1,000,000 micro-units)
- **Provider Stake Required**: 10 CLINIC (10,000,000 micro-units)
- **Derivative Creation Fee**: 5 CLINIC (5,000,000 micro-units)
- **Initial Supply**: 100,000 CLINIC minted to contract owner

### Data Structures

#### Provider Registry
```clarity
{
    registered-at: uint,
    total-sessions: uint,
    rating: uint,
    rating-count: uint,
    staked-amount: uint,
    specialization: string-ascii 50,
    active: bool
}
```

#### Session Data
```clarity
{
    provider: principal,
    patient: principal,
    session-type: string-ascii 30,
    timestamp: uint,
    duration: uint,
    completed: bool,
    rated: bool
}
```

#### Derivative Instruments
```clarity
{
    name: string-ascii 50,
    metric-type: string-ascii 30,
    creator: principal,
    created-at: uint,
    total-value-locked: uint,
    performance-index: uint,
    active: bool
}
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js 14+ (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ClinicFlow
```

2. Install dependencies:
```bash
cd ClinicFlow_contract
npm install
```

3. Run Clarinet check to verify contract syntax:
```bash
clarinet check
```

4. Start local development console:
```bash
clarinet console
```

## Usage Examples

### For Healthcare Providers

#### Register as a Provider
```clarity
(contract-call? .ClinicFlow register-provider "Cardiology")
```
Requires: Minimum 10 CLINIC tokens in wallet for staking.

#### Deactivate Provider Account
```clarity
(contract-call? .ClinicFlow deactivate-provider)
```
Returns staked tokens to provider.

### For Patients

#### Create a Telemedicine Session
```clarity
(contract-call? .ClinicFlow create-session
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    "consultation"
    u30)
```
Parameters:
- Provider principal address
- Session type (e.g., "consultation", "follow-up", "emergency")
- Duration in minutes

#### Rate a Completed Session
```clarity
(contract-call? .ClinicFlow rate-session
    u0
    u5
    "Excellent care and professional service")
```
Parameters:
- Session ID
- Rating (1-5)
- Feedback text (max 200 characters)

### For Derivative Participants

#### Create a Healthcare Derivative
```clarity
(contract-call? .ClinicFlow create-derivative
    "TelehealthAdoption2024"
    "adoption-rate")
```
Requires: 5 CLINIC tokens for creation fee.

#### Stake in a Derivative
```clarity
(contract-call? .ClinicFlow stake-in-derivative u0 u50000000)
```
Stake 50 CLINIC tokens in derivative ID 0.

#### Unstake from a Derivative
```clarity
(contract-call? .ClinicFlow unstake-from-derivative u0 u25000000)
```
Withdraw 25 CLINIC tokens from derivative position.

### Token Operations

#### Transfer CLINIC Tokens
```clarity
(contract-call? .ClinicFlow transfer
    u1000000
    tx-sender
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC
    none)
```

#### Check Token Balance
```clarity
(contract-call? .ClinicFlow get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Provider Management
- `register-provider(specialization)` - Register as a healthcare provider with required stake
- `deactivate-provider()` - Deactivate provider status and retrieve stake

#### Session Management
- `create-session(provider, session-type, duration)` - Create a new telemedicine session
- `complete-session(session-id)` - Mark session as complete and distribute rewards
- `rate-session(session-id, rating, feedback)` - Rate completed session (patients only)

#### Derivative Operations
- `create-derivative(name, metric-type)` - Create new synthetic derivative instrument
- `stake-in-derivative(derivative-id, amount)` - Stake tokens in derivative
- `unstake-from-derivative(derivative-id, amount)` - Withdraw tokens from derivative

#### SIP-010 Token Functions
- `transfer(amount, sender, recipient, memo)` - Transfer tokens between accounts
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol
- `get-decimals()` - Returns decimal precision
- `get-balance(who)` - Returns account balance
- `get-total-supply()` - Returns total token supply
- `get-token-uri()` - Returns token metadata URI

#### Administrative Functions
- `toggle-protocol()` - Enable/disable protocol operations (owner only)
- `mint-tokens(amount, recipient)` - Mint new tokens (owner only)
- `update-derivative-index(derivative-id, new-index)` - Update derivative performance index (owner only)

### Read-Only Functions

- `get-provider(provider)` - Retrieve provider information
- `get-session(session-id)` - Retrieve session details
- `get-derivative(derivative-id)` - Retrieve derivative information
- `get-derivative-position(derivative-id, user)` - Retrieve user's derivative position
- `get-session-rating(session-id)` - Retrieve session rating and feedback
- `get-protocol-stats()` - Retrieve overall protocol statistics
- `is-protocol-enabled()` - Check if protocol is currently enabled

## Deployment Guide

### Local Testnet Deployment

1. Configure network settings in `settings/Devnet.toml`:
```toml
[network]
name = "devnet"
```

2. Deploy contract using Clarinet:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Update `settings/Testnet.toml` with deployment parameters
2. Deploy to Stacks testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`
2. Ensure sufficient STX for deployment fees
3. Deploy to production:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Steps

1. Verify contract deployment on Stacks explorer
2. Mint initial token supply to treasury or distribution contracts
3. Configure protocol parameters if needed
4. Test critical functions on testnet before mainnet usage
5. Update token metadata URI with proper IPFS or hosted metadata

## Security Considerations

### Access Control
- Contract owner has exclusive rights to mint tokens and update derivative indices
- Only session participants (provider or patient) can complete sessions
- Only patients can rate sessions after completion
- Provider stake requirements prevent spam and ensure commitment

### Financial Security
- Staking requirements align incentives for quality service
- All token transfers use native Clarity fungible token operations
- Provider stakes are locked until deactivation
- Derivative positions properly track entry indices for fair valuation

### Input Validation
- Session durations must be greater than zero
- Ratings constrained to 1-5 range
- Amount validations prevent zero-value transactions
- Duplicate registration prevention
- Session completion and rating state checks

### Known Limitations
- Provider deactivation immediately returns stakes (consider time-locks for disputes)
- Derivative performance indices require manual updates by owner
- No slashing mechanism for provider misconduct
- Session completion can be triggered by either party (consider escrow mechanism)
- Rating system has no fraud prevention beyond one-rating-per-session

### Best Practices
- Providers should maintain sufficient token balance for operations
- Patients should verify provider ratings before sessions
- Always check protocol enabled status before operations
- Monitor derivative performance indices before staking
- Keep private keys secure; contract interactions are irreversible

## Error Codes

- `u100` - Operation restricted to contract owner
- `u101` - Unauthorized access attempt
- `u102` - Invalid or inactive provider
- `u103` - Invalid session reference
- `u104` - Insufficient token balance
- `u105` - Provider already registered
- `u106` - Invalid amount parameter
- `u107` - Session not yet completed
- `u108` - Session already rated
- `u109` - Invalid derivative reference

## Development

### Running Tests
```bash
clarinet test
```

### Type Checking
```bash
clarinet check
```

### Console Testing
```bash
clarinet console
```

Example console commands:
```clarity
;; Get protocol statistics
(contract-call? .ClinicFlow get-protocol-stats)

;; Check total supply
(contract-call? .ClinicFlow get-total-supply)

;; View provider details
(contract-call? .ClinicFlow get-provider 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## License

This project is available under standard open source licensing terms. Review the license file for specific terms and conditions.

## Contributing

Contributions are welcome. Please ensure all contributions:
- Pass Clarinet check without errors
- Include appropriate test coverage
- Follow Clarity best practices
- Document new features in README

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team through established channels.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Implements the SIP-010 fungible token standard for interoperability with Stacks ecosystem wallets and applications.