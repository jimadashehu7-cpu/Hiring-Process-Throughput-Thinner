# Hiring-Process-Throughput-Thinner

**Converts strong candidates into scheduling artifacts.**

## Overview

Hiring-Process-Throughput-Thinner is a decentralized smart contract system built on the Stacks blockchain using Clarity. This project automates and optimizes the modern hiring process through two core smart contracts that handle candidate evaluation and interview scheduling with cryptographic transparency.

## Description

The system leverages blockchain technology to create an immutable, auditable hiring pipeline that transforms candidate applications into structured scheduling artifacts. By encoding hiring logic on-chain, organizations can ensure fairness, transparency, and efficiency in their recruitment processes.

## Architecture

### Smart Contracts

#### 1. resume-ocr-overfitter
**Purpose:** Rejects humans for failing keyword k-nearest-neighbor vibes

This contract implements an automated resume screening system that:
- Parses and analyzes candidate resumes using keyword matching algorithms
- Applies k-nearest-neighbor (k-NN) classification to determine candidate fit
- Assigns viability scores based on keyword density and semantic proximity
- Automatically filters candidates below threshold values
- Maintains an on-chain record of all screening decisions

**Key Features:**
- Keyword extraction and weighting system
- Configurable similarity thresholds
- Candidate scoring and ranking
- Immutable screening audit trail

#### 2. panelist-availability-solver
**Purpose:** Computes earliest interview slot: 7 weeks from never

This contract manages the complex scheduling logic for interview panels:
- Collects availability windows from multiple interviewers
- Calculates optimal interview slots using constraint satisfaction
- Handles timezone conversions and business hour restrictions
- Generates scheduling artifacts with buffer time allocations
- Manages interview slot reservations and conflicts

**Key Features:**
- Multi-panelist availability aggregation
- Constraint-based scheduling algorithm
- Calendar conflict resolution
- Interview slot booking and cancellation

## Technical Stack

- **Language:** Clarity
- **Blockchain:** Stacks
- **Development Tool:** Clarinet
- **Testing Framework:** Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/jimadashehu7-cpu/Hiring-Process-Throughput-Thinner.git

# Navigate to project directory
cd Hiring-Process-Throughput-Thinner

# Install dependencies
npm install
```

### Running Tests

```bash
# Check contract syntax
clarinet check

# Run test suite
npm test
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet (configure settings/Testnet.toml first)
clarinet deploy --testnet
```

## Contract Interfaces

### resume-ocr-overfitter

**Public Functions:**
- `submit-resume` - Submit candidate resume for screening
- `get-candidate-score` - Retrieve screening score
- `update-keywords` - Modify keyword matching criteria
- `get-screening-result` - Check candidate pass/fail status

### panelist-availability-solver

**Public Functions:**
- `register-availability` - Panelist submits available time slots
- `request-interview` - Candidate requests interview scheduling
- `find-earliest-slot` - Calculate next available interview time
- `book-slot` - Reserve interview time
- `cancel-booking` - Release reserved slot

## Development Workflow

1. Write contract code in `contracts/` directory
2. Run `clarinet check` to validate syntax
3. Write tests in `tests/` directory
4. Run test suite with `npm test`
5. Deploy to devnet for integration testing
6. Deploy to testnet for staging validation
7. Deploy to mainnet for production

## Project Structure

```
Hiring-Process-Throughput-Thinner/
├── contracts/
│   ├── resume-ocr-overfitter.clar
│   └── panelist-availability-solver.clar
├── tests/
│   ├── resume-ocr-overfitter.test.ts
│   └── panelist-availability-solver.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Design Principles

- **Transparency:** All hiring decisions recorded on-chain
- **Fairness:** Deterministic algorithms eliminate human bias
- **Efficiency:** Automated screening reduces time-to-hire
- **Auditability:** Complete history of all hiring actions
- **Decentralization:** No single point of control or failure

## Use Cases

1. **Corporate Recruitment:** Large enterprises automating high-volume hiring
2. **Startup Hiring:** Small teams ensuring fair evaluation processes
3. **Recruitment Agencies:** Managing candidate pipelines across clients
4. **Academic Hiring:** Universities conducting transparent faculty searches
5. **Government Jobs:** Public sector ensuring equitable hiring practices

## Security Considerations

- Input validation on all public functions
- Access control for administrative operations
- Protection against reentrancy attacks
- Safe arithmetic operations to prevent overflow
- Proper error handling and assertion checks

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure `clarinet check` passes
5. Submit a pull request with clear description

## License

MIT License - See LICENSE file for details

## Contact

**GitHub:** [@jimadashehu7-cpu](https://github.com/jimadashehu7-cpu)

## Acknowledgments

Built with Clarinet by Hiro Systems and powered by the Stacks blockchain.

---

*Note: This project is for demonstration purposes. Real-world hiring decisions should include human oversight and comply with employment regulations.*
