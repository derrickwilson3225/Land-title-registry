# Land Title Registry

A blockchain-based property ownership platform built on the Stacks blockchain using Clarity smart contracts. This system maintains immutable land title records, tracks transfer history, and enables lien verification with a transparent chain of title.

## Overview

The Land Title Registry system provides a decentralized solution for property title management, offering transparency, immutability, and efficient verification of property ownership. By leveraging blockchain technology, this platform eliminates traditional paperwork bottlenecks and reduces the risk of title fraud.

## Features

### Core Functionality

- **Property Title Registration**: Record new property titles with detailed ownership information
- **Ownership Transfer Tracking**: Complete audit trail of all property ownership changes
- **Lien Management**: Record, verify, and track liens against properties
- **Chain of Title**: Maintain comprehensive ownership history for each property
- **Title Search**: Query property records and ownership history
- **Verification Services**: Validate current ownership and lien status

### Key Benefits

- **Immutability**: All records are permanently stored on the blockchain
- **Transparency**: Public verification of property ownership and liens
- **Security**: Cryptographic protection against unauthorized modifications
- **Efficiency**: Instant title searches and verification
- **Fraud Prevention**: Tamper-proof records reduce title fraud risk

## Architecture

### Smart Contract: title-registrar

The core smart contract manages all property title operations including:

- Property registration and title issuance
- Ownership transfer processing
- Lien recording and verification
- Historical record maintenance
- Search and query functions

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites

- Node.js (v14 or higher)
- Clarinet CLI
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/derrickwilson3225/Land-title-registry.git

# Navigate to project directory
cd Land-title-registry

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Contract Usage

### Registering a Property Title

```clarity
(contract-call? .title-registrar register-property 
  property-id 
  owner-principal 
  legal-description 
  property-details)
```

### Transferring Ownership

```clarity
(contract-call? .title-registrar transfer-ownership 
  property-id 
  new-owner 
  transfer-details)
```

### Recording a Lien

```clarity
(contract-call? .title-registrar record-lien 
  property-id 
  lien-holder 
  lien-amount 
  lien-type)
```

### Searching Title History

```clarity
(contract-call? .title-registrar get-title-history property-id)
```

## Use Cases

### For Property Owners
- Prove ownership instantly
- Track property history
- Monitor liens and encumbrances
- Facilitate faster property sales

### For Title Companies
- Streamline title searches
- Reduce verification time
- Lower operational costs
- Minimize fraud risk

### For Government Agencies
- Maintain official property records
- Enable public record access
- Reduce administrative burden
- Improve record accuracy

### For Lenders
- Verify property ownership quickly
- Check lien status before lending
- Record mortgage liens securely
- Monitor lien priority

## Security Considerations

- All transactions require proper authorization
- Property transfers validate ownership before execution
- Lien records are immutable once created
- Historical records cannot be altered or deleted
- Role-based access control for administrative functions

## Data Privacy

While blockchain provides transparency, the system implements privacy controls:
- Sensitive personal information stored off-chain
- On-chain records contain only necessary property identifiers
- Access controls for detailed property information
- Compliance with data protection regulations

## Future Enhancements

- Integration with government property databases
- Multi-signature requirements for high-value transfers
- Automated title insurance processing
- Cross-jurisdictional title verification
- Mobile application for property owners
- Real-time notifications for title changes

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific test file
npm test title-registrar.test.ts

# Check contract syntax
clarinet check
```

## Deployment

### Testnet Deployment

```bash
# Configure testnet settings
clarinet deploy --testnet

# Verify deployment
clarinet console --testnet
```

### Mainnet Deployment

```bash
# Configure mainnet settings
clarinet deploy --mainnet
```

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- Open an issue on GitHub
- Contact the development team
- Check documentation at [project wiki]

## Acknowledgments

Built with Clarity on the Stacks blockchain, enabling Bitcoin-secured smart contracts for real-world property management applications.

---

**Note**: This is a demonstration project. For production use, ensure compliance with local property laws and regulations, implement proper access controls, and conduct thorough security audits.
