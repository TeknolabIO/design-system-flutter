# ADR 0001: Package layout

Status: accepted

## Context
Apps currently import a tier package, and tier packages expose different names and underlayers.

## Decision
Add `ds_contract` as the only component API, `ds_adapter_support` for shared gap filling, and `ds` as the app facade. Convert `ds_starter`, `ds_shadcn`, `ds_mix` and `ds_material` into adapters. Retire `ds_foundation` as a public package.

## Consequences
Apps can depend on one package. Existing tier package names change role. Migration must keep old imports compiling through deprecated aliases during v2.0.
