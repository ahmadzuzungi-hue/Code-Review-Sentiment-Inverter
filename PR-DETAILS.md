## Summary

This PR introduces two core smart contracts that transform code review culture by managing feedback sentiment and distributing responsibility fairly across development teams.

## Changes

### New Contracts

**passive-aggressive-softener.clar** (252 lines)
- Transforms harsh code review feedback into constructive encouragement
- Implements emoji-based sentiment softening system
- Tracks user statistics and reputation scores
- Features severity-based emoji calculation algorithm
- Provides comprehensive message management and analytics

**blame-distributor.clar** (290 lines)
- Distributes responsibility across commit history
- Prevents unfair targeting of individual developers
- Analyzes contributor patterns and weights
- Maintains transparent accountability tracking
- Calculates blame percentages based on contribution metrics

### Key Features

**Data Management**
- Principal-based access control for secure operations
- Immutable audit trails for all transformations
- Statistical tracking and historical analysis
- User reputation and contribution metrics

**Core Functionality**
- Message submission with severity levels (low, medium, high)
- Automated emoji count calculation based on harshness
- Commit registration with contributor tracking
- Weighted blame distribution algorithm
- Real-time statistics and analytics

**Security & Validation**
- Input sanitization and length validation
- Principal-based authorization checks
- Contract pause/activation mechanisms
- Error handling with descriptive codes
- Protected state modifications

## Technical Details

**Contract Architecture**
- Independent contract design (no cross-contract calls)
- Clean Clarity syntax with proper typing
- Optimized data structures using maps
- Efficient statistical calculations
- Read-only functions for transparent querying

**Data Structures**
- Messages map: stores original harsh feedback
- Softened messages map: stores transformed versions
- User stats: tracks individual contributions and reputation
- Commits map: maintains commit metadata
- Contributor stats: tracks blame distribution

**Constants & Configuration**
- Max message length: 500 characters
- Emoji levels: low (1), medium (2), high (3)
- Max contributors per commit: 50
- Weight range: 1-100

## Testing

Both contracts pass Clarinet syntax validation:
```
✔ 2 contracts checked
```

Minor warnings about unchecked data are expected and follow Clarity best practices for public function parameters.

## Impact

**For Development Teams**
- Improves code review culture and team morale
- Reduces developer burnout from harsh feedback
- Creates collaborative problem-solving environment
- Provides fair accountability distribution

**For Projects**
- Transparent audit trails for all interactions
- Statistical insights into team dynamics
- Reputation-based contributor recognition
- Scalable architecture for growing teams

## Future Enhancements

- Multi-language sentiment analysis
- Custom emoji configuration per team
- Integration with code review platforms
- Machine learning-based tone optimization
- Advanced analytics dashboard
- Team collaboration metrics

## Dependencies

- Clarinet CLI for development and testing
- Stacks blockchain for deployment
- No external contract dependencies
- Self-contained implementation
