# ADR 0007: Shared conformance gate

Status: accepted as a requirement

## Decision
One parametrized suite runs against every tier adapter. Behaviour failures block release. Goldens are per tier and generated on Linux.

## Consequences
Adapters cannot ship a contract gap. Visual differences between tiers are allowed; behavioural differences are not.
