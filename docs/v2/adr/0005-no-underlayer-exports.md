# ADR 0005: No underlayer exports

Status: accepted as a requirement

## Context
`ds_shadcn` exports `shadcn_ui`, and `ds_mix` exports `mix` and `remix`.

## Decision
No public library exports an underlayer. A CI boundary check enforces this. Anything outside the contract is requested from the design system.

## Consequences
Apps cannot depend on underlayer widgets. Features that apps currently take from underlayers must be added to the contract or explicitly rejected.
