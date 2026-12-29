# ADR 0003: Tier registration

Status: proposed

## Context
Contract widgets must render with the tier chosen at startup without tier-specific widget types in screens.

## Decision
A `DsTier` object provides a renderer registry. `DsApp` installs it in `DsTierScope`. Each contract widget delegates painting to its renderer and enforces behaviour before delegation.

## Consequences
Adapters implement interfaces instead of subclassing public widgets. Tests can install a tier scope directly. A missing scope is a programming error with a clear message.
