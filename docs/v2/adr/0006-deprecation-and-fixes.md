# ADR 0006: Deprecation aliases and dart fix

Status: accepted as a requirement

## Decision
v2.0 keeps deprecated aliases that point to canonical names. The tier packages re-export those aliases, so old imports keep compiling, and they do not export underlayers. Migration uses `lib/fix_data.yaml` and `dart fix`. v3.0 removes aliases after apps migrate. The MCP servers are rewritten in Go in v3 (leandromsales/bot-design-system#24).

## Consequences
Old code keeps compiling in v2.0 with warnings. Some migrations, such as app roots and underlayer widgets, need manual steps documented in MIGRATION.md.
