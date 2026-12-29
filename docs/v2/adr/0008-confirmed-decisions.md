# ADR 0008: Confirmed v2 decisions

Status: accepted

## Decision

Leandro confirmed:

1. Apps depend only on the facade package `ds`. The four tier packages keep their names and become adapter packages.
2. In v2, `DsSelect` defaults to `DsFieldStyle.outlined`, aligned with `DsTextField`. This changes the v1 default `labelAbove` and is recorded as a visual default change in MIGRATION.md.
3. Density is a generic `DsApp` option, `DsDensity`, honoured by every tier.
4. In v2.0, tier packages re-export the deprecated aliases so old imports keep compiling, without exporting underlayers.
5. Adapters use the underlayer native widget whenever it meets the contract. Custom painting is allowed only to fill gaps, and each case is documented in the capability matrix.
6. The v2 MCP review stays in TypeScript. In v3, the MCP servers are rewritten in Go (leandromsales/bot-design-system#24).

## Consequences

Implementers treat these as fixed requirements. Open questions from the first design draft are closed.
