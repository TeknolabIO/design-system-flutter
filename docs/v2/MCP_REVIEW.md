# MCP review work package

This is WP-20. It is planned here and not executed in the design part.

## Goal

Rewrite the design-system MCP, skills and agent instructions around the v2 contract so implementers and app developers can learn the contract and migrate without reading adapter source.

## Scope

- `mcp-server/src/mcp.ts`: server instructions, tools, prompts and starter snippets.
- `AGENTS.md`.
- `skills/choose-flutter-tier/SKILL.md`, `skills/apply-flutter-admin-shell/SKILL.md`, `skills/configure-flutter-brand-tokens/SKILL.md`.
- Package READMEs.
- New migration content generated from [MIGRATION.md](MIGRATION.md) and [CONTRACT.md](CONTRACT.md).

## Required changes

1. Instructions describe one contract and startup tier selection, and state that apps must not import underlayers.
2. Tier recommendation remains available, but the answer names a tier factory, not a different widget API.
3. Package docs describe `ds`, `ds_contract`, tokens and adapters, and mark adapters as internal.
4. Add tool `get_migration_guide` returning the old-to-new table, deprecation policy and `dart fix` steps.
5. Add tool or prompt `map_component` that maps an old name to the canonical name and parameters.
6. Add prompt `migrate-to-v2`.
7. Starter snippets use `DsApp` and `package:ds/ds.dart`.
8. Skills stop telling agents to use `ShadcnAdminShellAdapter`, `DsMaterialAdminShell`, `DsCatalogButton` or underlayer widgets.
9. Document conformance expectations for implementers.

## Acceptance

- MCP responses no longer recommend importing `shadcn_ui`, `mix` or `remix`.
- `get_migration_guide` returns every row of the migration table.
- AGENTS.md and skills name canonical components only, except in migration notes.
- Existing MCP authentication behaviour is unchanged.

## Language

The v2 MCP review stays in TypeScript, in `mcp-server/src/mcp.ts`.

In v3, when deprecated aliases are removed and the MCP instructions are cleaned up, the MCP servers are rewritten in Go. That rewrite is tracked in [leandromsales/bot-design-system#24](https://github.com/leandromsales/bot-design-system/issues/24). WP-20 must not start the Go rewrite.

## Estimate

5 engineer-days. Depends on WP-17 and WP-18.
