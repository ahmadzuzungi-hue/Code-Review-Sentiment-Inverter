# Code-Review-Sentiment-Inverter

A Clarity smart contract system that translates harsh feedback into constructive encouragement or vice versa, helping maintain healthy code review cultures.

## Overview

The Code-Review-Sentiment-Inverter is a blockchain-based sentiment transformation system built on the Stacks blockchain using Clarity. This project provides two specialized contracts that help development teams manage code review feedback in more constructive and balanced ways.

## Features

### Passive-Aggressive-Softener Contract
- Adds emoji and smiley faces to shield fragile developer egos
- Transforms harsh technical criticism into encouraging feedback
- Maintains message authenticity while improving tone
- Tracks sentiment conversion history
- Provides statistical analysis of tone improvements

### Blame-Distributor Contract
- Spreads responsibility across the entire commit history
- Analyzes commit patterns to fairly distribute accountability
- Prevents unfair targeting of individual developers
- Creates collaborative problem-solving environment
- Maintains transparent audit trails

## Architecture

The system consists of two independent smart contracts:

1. **passive-aggressive-softener.clar** - Handles sentiment transformation and tone optimization
2. **blame-distributor.clar** - Manages responsibility distribution and commit analysis

Both contracts operate independently without cross-contract calls or trait dependencies, ensuring simplicity and reliability.

## Smart Contract Components

### Data Structures
- Review feedback storage with sentiment metadata
- User reputation and contribution tracking
- Historical sentiment transformation logs
- Commit responsibility mappings

### Core Functions
- Sentiment analysis and transformation
- Emoji insertion algorithms
- Responsibility calculation and distribution
- Statistical reporting and analytics

### Security Features
- Principal-based access control
- Input validation and sanitization
- Immutable audit trails
- Protected data structures

## Use Cases

1. **Development Teams**: Improve code review culture by automatically softening harsh feedback
2. **Open Source Projects**: Maintain welcoming environments for new contributors
3. **Enterprise Organizations**: Reduce developer burnout from critical feedback
4. **Educational Platforms**: Create supportive learning environments for coding students

## Technical Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet testing suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Code-Review-Sentiment-Inverter

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Deployment

Deploy contracts to Stacks blockchain using Clarinet:

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Development

### Project Structure
```
Code-Review-Sentiment-Inverter/
├── contracts/
│   ├── passive-aggressive-softener.clar
│   └── blame-distributor.clar
├── tests/
├── settings/
├── Clarinet.toml
└── README.md
```

### Running Tests
```bash
clarinet test
```

### Checking Contracts
```bash
clarinet check
```

## Contributing

We welcome contributions! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is open source and available under the MIT License.

## Support

For questions, issues, or feature requests, please open an issue on GitHub.

## Roadmap

- [ ] Multi-language sentiment analysis
- [ ] Custom emoji packs
- [ ] Integration with popular code review platforms
- [ ] Machine learning-based tone optimization
- [ ] Analytics dashboard
- [ ] Team collaboration features

## Acknowledgments

Built with Clarity and Clarinet on the Stacks blockchain, empowering developers to create more positive and productive code review experiences.
