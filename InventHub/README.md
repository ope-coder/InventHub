# InventHub 

A decentralized technology innovation platform where inventors pitch ideas and backers fund them through blockchain-based investments with prototype-by-prototype milestone releases.

## Overview

InventHub connects visionary inventors with forward-thinking backers who want to fund the next breakthrough technology. Inventions are divided into prototype phases, with capital released as each prototype is completed and approved by the tech director.

## Key Features

- **Innovation Proposals**: Inventors submit tech concepts with detailed proposals
- **Backer-Funded Development**: Community members invest in promising inventions
- **Prototype-Based Milestones**: Funds released per completed prototype phase
- **Backer Consensus**: 55% support required for invention funding
- **Transparent Development**: All phases and reports recorded on-chain

## Core Concepts

### Tech Inventions
Each invention proposal includes:
- Invention name and technical proposal
- Total capital required
- Multiple prototype phases (1-5)
- Pitch duration (~7 days)

### Prototype Phases
Individual development stages:
- Phase-specific funding allocations
- Objective descriptions
- Development reports
- Status tracking (Designing → Testing → Launched)

### Backer Investments
Community funding mechanism:
- Minimum 200 STX investment
- Support or oppose invention
- Voting influence based on investment size

## Smart Contract Functions

### For Inventors

**propose-tech-invention**
```clarity
(propose-tech-invention 
    "Quantum Battery Array" 
    "A revolutionary energy storage system using quantum mechanics..." 
    u5000000 
    u4)
```

**design-prototype-phase**
```clarity
(design-prototype-phase invention-id u0 u1000000 "Phase 1: Proof of concept with basic quantum cells...")
```

**submit-development-report**
```clarity
(submit-development-report invention-id prototype-id "Successfully demonstrated 3x energy density...")
```

### For Backers

**provide-backer-investment**
```clarity
(provide-backer-investment invention-id true u1000)
```

### For Tech Director (Admin)

**approve-prototype-completion**
```clarity
(approve-prototype-completion invention-id prototype-id)
```

## Read-Only Functions

- `get-tech-invention` - Retrieve invention details
- `get-prototype-phase` - View prototype information
- `get-backer-investment` - Check investment status
- `get-invention-verdict` - Determine funding decision
- `get-invention-counter` - Total inventions proposed
- `get-backer-records` - View backer's investment history

## Invention Status Flow

```
PITCHING → (consensus reached) → FUNDED/REJECTED
   ↓
DESIGNING → TESTING → LAUNCHED
   ↓
PATENTED (all prototypes completed)
```

## Constants & Limits

- **Minimum Investment**: 200 STX
- **Pitch Duration**: 672 blocks (~7 days)
- **Funding Threshold**: 55%
- **Max Capital**: 600,000,000 microSTX
- **Prototype Limit**: 1-5 per invention
- **Min Invention Name**: 8 characters
- **Min Proposal**: 20 characters

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u400 | ERR_DIRECTOR_ONLY | Action restricted to tech director |
| u401 | ERR_INVALID_INVENTION | Invention ID doesn't exist |
| u402 | ERR_DUPLICATE_INVESTMENT | Already invested in this invention |
| u403 | ERR_INSUFFICIENT_CAPITAL | Below minimum investment amount |
| u404 | ERR_PITCH_EXPIRED | Pitch period ended |
| u405 | ERR_PROTOTYPE_INVALID | Invalid prototype configuration |
| u406 | ERR_INVENTION_NOT_FUNDED | Invention needs funding approval |
| u407 | ERR_INVALID_CAPITAL | Capital outside valid range |
| u408 | ERR_INVALID_PROTOTYPE_COUNT | Invalid number of prototypes |
| u409 | ERR_INVALID_INVENTION_NAME | Invention name too short |
| u410 | ERR_INVALID_PROPOSAL | Proposal too short |

## Use Cases

1. **Hardware Startups**: Fund physical product development
2. **Software Innovation**: Back breakthrough algorithms
3. **Clean Tech**: Support sustainable technology
4. **Medical Devices**: Finance healthcare innovations
5. **AI Research**: Crowdfund machine learning projects

## Security Features

- Single investment per backer per invention
- Time-locked pitch periods
- Prototype-based fund releases
- Immutable development records
- Weighted voting prevents manipulation

## Development Workflow

### Pitch Phase
- Inventor presents concept with technical details
- Backers review and invest
- 7-day window for community decision

### Prototype Development
- Inventor designs each phase with objectives
- Submits development reports on completion
- Tech director reviews and validates

### Capital Distribution
- Funds locked in smart contract
- Released per approved prototype
- Automatic STX transfer on validation

## Future Enhancements

- Patent NFTs for inventors
- Royalty distribution system
- Reputation scoring for inventors
- Secondary market for invention stakes
- IP rights management

## Example Invention Structure

```
Invention: "Neural Interface Chip"
Capital Required: 5,000,000 microSTX
Prototypes: 5

Phase 0: Concept Validation (800,000 STX)
Phase 1: Circuit Design (1,000,000 STX)
Phase 2: Prototype Assembly (1,200,000 STX)
Phase 3: Animal Testing (1,000,000 STX)
Phase 4: Human Trials (1,000,000 STX)
```

## Backer Benefits

- **Early Investment**: Ground-floor opportunity
- **IP Ownership**: Potential rights in invention
- **Milestone Visibility**: Track progress transparently
- **Community Input**: Vote on project direction
- **ROI Potential**: Share in commercial success

## Inventor Benefits

- **Direct Funding**: No VC intermediaries
- **Retain Control**: Maintain IP ownership
- **Community Support**: Build engaged backer base
- **Transparent Process**: Clear milestone payments
- **Global Reach**: Access worldwide investors

## Innovation Categories

-  **Biotechnology**: Medical and life sciences
-  **Robotics**: Automation and AI
-  **Energy**: Clean and renewable tech
-  **Computing**: Hardware and software
-  **Aerospace**: Space and aviation
-  **IoT**: Connected devices
-  **Security**: Cybersecurity solutions
