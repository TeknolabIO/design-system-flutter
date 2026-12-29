# ADR 0004: Behaviour in the contract, gaps filled above underlayers

Status: accepted

## Context
Underlayers differ. For example, `ShadButton` has `enabled` but no loading flag, while `RemixButton` has both.

## Decision
The contract normalizes callbacks and semantics. Adapters use native underlayer features when they match the contract, and otherwise wrap the underlayer with shared gap helpers. Adapters use the underlayer's native widget whenever it meets the contract. Custom painting is allowed only to fill gaps, and each case is documented in CAPABILITY_MATRIX.md.

## Consequences
Every tier can pass the same conformance suite. Wrappers must preserve contract alignment, such as equal height of outlined selects and text fields.
