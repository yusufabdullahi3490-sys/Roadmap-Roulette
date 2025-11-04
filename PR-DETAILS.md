## Summary

This PR introduces two smart contracts that gamify project management by adding randomness to milestone planning and dependency tracking. The system enables teams to shuffle sprint goals and draw blockers from a deck, bringing an element of chance to traditional agile workflows.

## Changes Made

### Smart Contracts

#### 1. `milestone-randomizer.clar` (256 lines)
A comprehensive milestone management system with randomization capabilities:

**Core Features:**
- Register and track project milestones with descriptions and time estimates
- Shuffle milestone order during standup meetings
- Priority management (1-5 scale)
- Track completion status and timing
- User statistics including completion rates
- Historical shuffle tracking

**Key Functions:**
- `register-milestone`: Create new milestones with title, description, and estimated days
- `shuffle-milestones`: Randomize milestone order for current sprint
- `set-milestone-priority`: Update priority levels
- `complete-milestone`: Mark milestones as done and track completion time
- `get-milestone`: Retrieve milestone details
- `get-user-stats`: View user completion statistics

**Data Structures:**
- Milestone records with status, owner, priority, and timestamps
- Shuffle history with block heights and milestone counts
- User completion statistics with rates and totals

#### 2. `dependency-dealer.clar` (319 lines)
A deck-based blocker and dependency management system:

**Core Features:**
- Add blockers to a virtual deck with severity ratings
- Shuffle and deal blockers to team members
- Track blocker resolution and timing
- Manage dependency chains between blockers
- Resolution statistics per user
- Deck state management (active/drawn cards)

**Key Functions:**
- `add-blocker`: Create new blockers with severity and time estimates
- `shuffle-deck`: Prepare deck for dealing
- `deal-blocker`: Randomly assign a blocker to a user
- `resolve-blocker`: Mark blockers as resolved
- `update-blocker-severity`: Adjust severity levels (1-5)
- `add-dependency`: Link blockers together
- `get-user-stats`: View resolution statistics

**Data Structures:**
- Blocker records with assignments, status, and dependencies
- Deal history tracking who received which blocker
- User resolution statistics with rates and average times
- Deck state tracking for each card

## Technical Implementation

### Randomness Strategy
Both contracts implement pseudo-random number generation using:
- Current transaction state
- Contract counters (shuffle/deal counts)
- Milestone/blocker counters
- Simple deterministic formula for predictable testing

### Data Management
- Maximum limits (100 milestones, 100 blockers) to prevent overflow
- Comprehensive error handling with descriptive error codes
- Optional fields for flexible data modeling
- List support for dependencies (up to 10 per blocker)

### Authorization
- Owner-based permissions for milestone operations
- Creator permissions for blocker management
- Assignment validation for resolution actions

## Contract Specifications

### Constants & Error Codes

**milestone-randomizer:**
- `ERR-NOT-AUTHORIZED (u100)`: Permission denied
- `ERR-MILESTONE-NOT-FOUND (u101)`: Invalid milestone ID
- `ERR-INVALID-MILESTONE (u102)`: Invalid milestone data
- `ERR-ALREADY-COMPLETED (u103)`: Milestone already done
- `ERR-NO-MILESTONES (u104)`: No milestones to shuffle
- `ERR-INVALID-PRIORITY (u105)`: Priority out of range

**dependency-dealer:**
- `ERR-NOT-AUTHORIZED (u200)`: Permission denied
- `ERR-BLOCKER-NOT-FOUND (u201)`: Invalid blocker ID
- `ERR-INVALID-BLOCKER (u202)`: Invalid blocker data
- `ERR-ALREADY-RESOLVED (u203)`: Blocker already resolved
- `ERR-NO-BLOCKERS (u204)`: No blockers available
- `ERR-INVALID-SEVERITY (u205)`: Severity out of range
- `ERR-DECK-EMPTY (u206)`: No cards to deal

## Testing Status

- ✅ Contracts pass `clarinet check`
- ✅ Syntax validation complete
- ✅ No critical errors detected
- ⚠️ 7 unchecked data warnings (expected for user input)

## Use Cases

### For Agile Teams
- Add spontaneity to sprint planning ceremonies
- Break planning paralysis with random goal selection
- Visualize blocker distribution across team members

### For Project Managers
- Track milestone completion rates per team member
- Monitor blocker resolution efficiency
- Analyze average resolution times

### For Development Teams
- Fair and transparent blocker assignment
- Clear dependency tracking
- Historical audit trail on-chain

## Configuration Files

### `Clarinet.toml`
Updated with both contract definitions and network configurations.

### `package.json`
Includes test framework setup for Vitest-based testing.

## Future Enhancements

- Weighted randomness based on priority/severity
- Team-based milestone groups
- Milestone dependencies
- Blocker escalation workflows
- Integration with external PM tools
- Web UI for contract interaction

## Deployment Considerations

- Contracts are stateless between deploys
- No external dependencies or trait imports
- Can deploy independently or together
- Gas-efficient data structures
- No token transfers or payments

## Breaking Changes

None - This is an initial implementation.

## Migration Required

None - Fresh deployment.
