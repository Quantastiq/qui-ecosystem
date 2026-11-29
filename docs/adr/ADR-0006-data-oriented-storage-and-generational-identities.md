# ADR-0006: Data-oriented storage and generational identities

**Status:** Accepted project constraint from the implementation plan; detailed implementation remains open.

## Context
The ecosystem needs stable boundaries and cross-platform architecture before implementation. Refer to `docs/architecture/implementation-plan/` for complete requirements.

## Decision
Adopt the constraint: **Data-oriented storage and generational identities**. This ADR records direction, not an assertion that the capability is implemented.

## Rationale
Preserves the stated requirements and supports independently versioned, testable libraries.

## Alternatives
Defer the decision, or use a competing architecture; rejected for this planning baseline.

## Consequences
Implementation must validate this decision with tests/benchmarks and revisit only through a superseding ADR. Any details not settled in the specifications remain unresolved proposals.
