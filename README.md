# Immigrant Services Directory

## Overview

The Immigrant Services Directory is a comprehensive blockchain-based platform designed to connect immigrants with essential legal services, language classes, job placement opportunities, and community resources. Built on the Stacks blockchain using Clarity smart contracts, this platform ensures transparent, verifiable, and secure coordination between service providers and immigrants seeking assistance.

## Purpose

This system aims to:
- **Connect immigrants with qualified service providers** across multiple categories (legal aid, education, employment, healthcare, housing)
- **Verify provider credentials** to ensure service quality and legitimacy
- **Track service utilization** for impact measurement and resource allocation
- **Coordinate appointments** efficiently between immigrants and providers
- **Measure outcomes** to continuously improve service delivery

## Key Features

### For Immigrants
- Browse verified service providers by category and location
- Book appointments with available providers
- Track service history and outcomes
- Rate and review services received
- Access multilingual support resources

### For Service Providers
- Register and maintain verified profiles
- Manage availability and capacity
- Track client interactions and outcomes
- Receive performance feedback
- Demonstrate impact to funders

### For Administrators
- Verify provider credentials
- Monitor system-wide metrics
- Generate impact reports
- Manage platform integrity
- Allocate resources based on data

## Smart Contract Architecture

### Services Coordinator Contract

The core smart contract manages:

1. **Provider Registration & Verification**
   - Credential verification
   - Category assignment
   - Status management
   - Capacity tracking

2. **Service Matching**
   - Client-provider pairing
   - Availability checking
   - Category-based filtering
   - Geographic matching

3. **Appointment Management**
   - Booking system
   - Status tracking
   - Completion verification
   - Cancellation handling

4. **Outcome Tracking**
   - Service completion records
   - Success metrics
   - Impact measurement
   - Utilization statistics

5. **Quality Assurance**
   - Provider ratings
   - Client feedback
   - Performance metrics
   - Compliance monitoring

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer-2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Suite
- **Network**: Stacks Mainnet/Testnet

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/ebabalola536/Immigrant-services-directory.git

# Navigate to project directory
cd Immigrant-services-directory

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Project Structure

```
Immigrant-services-directory/
├── contracts/
│   └── services-coordinator.clar    # Main smart contract
├── tests/
│   └── services-coordinator.test.ts # Contract tests
├── settings/
│   ├── Devnet.toml                  # Development network config
│   ├── Testnet.toml                 # Testnet configuration
│   └── Mainnet.toml                 # Mainnet configuration
├── Clarinet.toml                     # Project configuration
└── README.md                         # This file
```

## Usage

### Deploying Contracts

```bash
# Check contract validity
clarinet check

# Run in console for testing
clarinet console

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/services-coordinator.test.ts
```

## Contract Functions

### Provider Management
- `register-provider`: Register a new service provider
- `verify-provider`: Admin function to verify provider credentials
- `update-provider-status`: Enable/disable provider accounts
- `get-provider-details`: Retrieve provider information

### Service Coordination
- `request-service`: Immigrant requests a service
- `match-service`: System matches immigrant with provider
- `book-appointment`: Schedule service appointment
- `complete-service`: Mark service as completed

### Outcome Tracking
- `record-outcome`: Log service outcome
- `rate-provider`: Submit provider rating
- `get-service-history`: View service utilization
- `get-provider-metrics`: Retrieve provider performance data

## Data Privacy

The system is designed with privacy in mind:
- Personal data is hashed or encrypted
- Only necessary information is stored on-chain
- Access controls limit data visibility
- Immigrants control their own data sharing

## Security Considerations

- All provider credentials are verified before activation
- Multi-signature admin controls for critical functions
- Rate limiting to prevent spam
- Regular security audits recommended

## Contributing

We welcome contributions! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## Roadmap

- **Phase 1**: Core contract deployment (Current)
- **Phase 2**: Web interface development
- **Phase 3**: Mobile application
- **Phase 4**: Integration with external verification services
- **Phase 5**: Multi-language support expansion

## Support

For questions or issues:
- Open a GitHub issue
- Contact: support@immigrant-services-directory.org

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built to serve immigrant communities with dignity, transparency, and efficiency. Special thanks to all service providers and community organizations working to support newcomers.

---

**Note**: This project is under active development. Smart contracts should be thoroughly audited before mainnet deployment with real funds.
