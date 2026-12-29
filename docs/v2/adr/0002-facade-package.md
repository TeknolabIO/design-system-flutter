# ADR 0002: Facade package

Status: accepted

## Context
Switching tier must be one startup configuration and screens must not change. If an app depends on a tier package, switching tier also changes the dependency, and tier packages currently leak underlayers.

## Decision
Apps depend on `ds`, which exports the contract, tokens, and `dsStarterTier`, `dsShadcnTier`, `dsMixTier`, `dsMaterialTier`. It does not export underlayers.

## Consequences
One import for every tier. The build may include unused adapters unless tree shaking drops unreferenced tier factories. Measure compiled size per tier during implementation.
