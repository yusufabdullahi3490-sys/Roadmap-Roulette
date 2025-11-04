# Roadmap-Roulette

## Overview

Roadmap-Roulette is a decentralized project management system that introduces an element of randomness and gamification to quarterly planning and milestone tracking. This Clarity smart contract project leverages the Stacks blockchain to create a transparent, immutable, and engaging way to manage project roadmaps.

## Description

Quarterly plans determined by a spin wheel. This innovative approach combines traditional project management with game mechanics to create a dynamic system where milestones can be shuffled and dependencies are dealt like cards from a deck.

## Core Concepts

### Milestone Randomization
The system allows teams to shuffle and randomize their goals during standup meetings, introducing flexibility and preventing planning rigidity while maintaining accountability through blockchain transparency.

### Dependency Management
Project blockers and dependencies are managed through a card-dealing metaphor, where impediments are drawn from a shuffled deck, helping teams visualize and prioritize technical debt and blockers in a novel way.

## Smart Contracts

### 1. milestone-randomizer
**Description:** Shuffles goals at standup

This contract handles the randomization of project milestones and goals. It provides functionality to:
- Register and store project milestones
- Shuffle milestone order using verifiable randomness
- Track milestone status and completion
- Maintain historical records of milestone arrangements

### 2. dependency-dealer
**Description:** Draws blockers from a shuffled deck

This contract manages project dependencies and blockers through a deck-based system. Key features include:
- Add dependencies and blockers to the deck
- Shuffle and deal dependencies to team members
- Track blocker resolution status
- Monitor dependency chains and relationships

## Technology Stack

- **Language:** Clarity
- **Blockchain:** Stacks
- **Development Tool:** Clarinet
- **Testing Framework:** Vitest

## Features

- ✅ Decentralized milestone tracking
- ✅ Verifiable randomness for goal shuffling
- ✅ Transparent dependency management
- ✅ Immutable project history
- ✅ Gamified project planning
- ✅ On-chain accountability

## Project Structure

```
Roadmap-Roulette/
├── contracts/
│   ├── milestone-randomizer.clar
│   └── dependency-dealer.clar
├── tests/
│   ├── milestone-randomizer.test.ts
│   └── dependency-dealer.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/yusufabdullahi3490-sys/Roadmap-Roulette.git

# Navigate to project directory
cd Roadmap-Roulette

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

## Usage

### Milestone Randomizer

```clarity
;; Register a new milestone
(contract-call? .milestone-randomizer register-milestone "Complete API integration" u30)

;; Shuffle milestones for the current sprint
(contract-call? .milestone-randomizer shuffle-milestones)

;; Get current milestone order
(contract-call? .milestone-randomizer get-milestone-order)
```

### Dependency Dealer

```clarity
;; Add a blocker to the deck
(contract-call? .dependency-dealer add-blocker "Database migration pending" u2)

;; Deal a random blocker
(contract-call? .dependency-dealer deal-blocker)

;; Mark blocker as resolved
(contract-call? .dependency-dealer resolve-blocker u1)
```

## Testing

Run the test suite to verify contract functionality:

```bash
npm test
```

Or use Clarinet directly:

```bash
clarinet test
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Use Cases

- **Agile Teams:** Add spontaneity to sprint planning
- **Remote Teams:** Create engagement through gamified planning
- **Product Managers:** Visualize and prioritize dependencies
- **Development Teams:** Track blockers transparently
- **Project Stakeholders:** Monitor progress on-chain

## Security Considerations

- All milestone and dependency data is stored on-chain
- Contract interactions require proper authentication
- Randomness is derived from blockchain entropy
- Historical records are immutable

## Roadmap

- ✅ Core milestone randomization functionality
- ✅ Dependency dealing system
- ⬜ Integration with common project management tools
- ⬜ Web-based UI for interaction
- ⬜ Advanced analytics and reporting
- ⬜ Multi-project support

## License

MIT License

## Contact

Project Link: [https://github.com/yusufabdullahi3490-sys/Roadmap-Roulette](https://github.com/yusufabdullahi3490-sys/Roadmap-Roulette)

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks](https://www.stacks.co/)
- Inspired by gamification principles and agile methodologies
