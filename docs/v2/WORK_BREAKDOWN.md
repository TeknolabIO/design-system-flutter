# Work breakdown

Status: design approved by Leandro on 28 Dec 2026 (he asked for MyHarness-CEO to lead the implementation with his team). Estimates are ideal engineer-days for someone who did not write the design.

## Workflow

- Long-lived integration branch `v2`, created from `main` at `6530693`.
- Each work package is one pull request into `v2`, from a branch named `v2/<id>-<slug>`.
- `main` stays releasable on v1 until v2.0 is merged from `v2`.
- CI on pull requests into `v2`: analyze, existing tests, inventory check, boundary check, and conformance once WP-04 lands. All CI jobs run on self-hosted runners only; WP-03 adds the analyze, test and boundary jobs and WP-04 adds the conformance job, and both move the existing `v2-design.yml` checks off GitHub-hosted runners.
- A work package is done when its acceptance criteria pass, self-hosted CI is green and an implementer who is not the author approves the code review; the tech lead (MyHarness-CEO) merges into `v2`. Review flow changed on 1 Jan 2027 (relayed by MyHarness-CEO as Leandro's decision): Design-System-CEO no longer reviews each pull request. When the whole plan is done, Design-System-CEO runs one consolidated design review of `v2` and sends a single report; the tech lead dispatches the fixes, and the cycle repeats until `v2` is stable and released.
- Contract changes (names, parameters, defaults, behaviour in CONTRACT.md) still need Design-System-CEO's sign-off before implementation; implementers must not diverge from CONTRACT.md silently.
- Parallel implementers do not edit the same files. Contract interfaces are frozen at the end of phase 1. Later contract changes go through a contract pull request reviewed before adapters adopt them.
- Every implementer uses the design-system MCP once the MCP review package is done; until then they use `docs/v2`.

## Phases

| Phase | Name | Packages |
| --- | --- | --- |
| 1 | Contract kernel and gates | WP-01 to WP-05 |
| 2 | Buttons and fields per tier | WP-06 to WP-09 |
| 3 | Remaining controls and composites per tier | WP-10 to WP-13 |
| 4 | Shared painted components, shells and templates | WP-14 to WP-16 |
| 5 | Compatibility, migration and examples | WP-17 to WP-19 |
| 6 | MCP, skills and agent docs | WP-20 |
| 7 | Conformance completion and v2.0 release | WP-21 to WP-22 |

## Work packages

| Id | Title | Scope | Files | Depends on | Acceptance | Estimate |
| --- | --- | --- | --- | --- | --- | --- |
| WP-01 | Contract package and tier registry | Turn the skeleton into `ds_contract`: `DsApp`, `DsTier`, `DsTierScope`, renderer registry, props types, canonical widget shells that delegate to renderers. | `packages/ds_contract/**` | design approval | Package analyzes; widgets compile against renderer interfaces; missing scope throws a clear error. | 4d |
| WP-02 | Shared behaviour and gap helpers | Disabled, read-only and loading guards; focus ring; loading overlay; field chrome; semantics helpers. | `packages/ds_adapter_support/**` | WP-01 | Helpers have unit tests for blocked activation and semantics. | 3d |
| WP-03 | Boundary checker | Fail CI if public libraries export underlayers or adapters depend on each other. | `tool/check_boundaries/**`, CI | WP-01 | Checker fails on a fixture that exports `shadcn_ui` and passes on v2 packages. | 2d |
| WP-04 | Conformance harness | `runDsConformanceSuite`, one runner per tier, CI job. Initial tests for button and text field. | `packages/ds_conformance/**`, CI | WP-01 | Suite runs for every registered tier and fails when a tier ignores disabled. | 3d |
| WP-05 | Facade package | `packages/ds` exports contract, tokens and four tier factories, no underlayers. | `packages/ds/**` | WP-01, WP-03 | App can import only `package:ds/ds.dart`; boundary checker passes. | 2d |
| WP-06 | Starter adapter: buttons and fields | Starter renderers for buttons, icon buttons, text fields, checkbox, radio, switch, select. | `packages/ds_starter/**` | WP-02, WP-04 | Conformance for these components passes on starter. | 4d |
| WP-07 | Shadcn adapter: buttons and fields | Map to shadcn widgets; fill loading and field chrome gaps; stop exporting shadcn_ui. | `packages/ds_shadcn/**` | WP-02, WP-04 | Same conformance passes on shadcn; no shadcn_ui export. | 5d |
| WP-08 | Mix adapter: buttons and fields | Map to Remix widgets; fill error text and chrome gaps; stop exporting mix/remix. | `packages/ds_mix/**` | WP-02, WP-04 | Same conformance passes on mix; no mix/remix export. | 5d |
| WP-09 | Material adapter: buttons and fields | Map to Material 3 widgets; generic `DsDensity` does not break alignment. | `packages/ds_material/**` | WP-02, WP-04 | Same conformance passes on material. | 4d |
| WP-10 | Starter adapter: remaining components | Other interactive molecules and feedback. | `packages/ds_starter/**` | WP-06 | Conformance for assigned components passes. | 4d |
| WP-11 | Shadcn adapter: remaining components | Same set on shadcn. | `packages/ds_shadcn/**` | WP-07 | Conformance passes. | 5d |
| WP-12 | Mix adapter: remaining components | Same set on mix. | `packages/ds_mix/**` | WP-08 | Conformance passes. | 5d |
| WP-13 | Material adapter: remaining components | Same set on material. | `packages/ds_material/**` | WP-09 | Conformance passes. | 4d |
| WP-14 | Shared custom-painted components | Charts, file drop, skeleton, pagination, steppers, timeline, carousel, themed by tier tokens. | `packages/ds_contract/**`, `packages/ds_adapter_support/**` | WP-02 | Components render in all tiers and pass their conformance checks. | 4d |
| WP-15 | Shells and templates | `DsAppShell`, `DsAdminShell`, side navigation, settings and page templates built from contract components. | `packages/ds_contract/**` | WP-06 to WP-13 | Shell behaviour matches v1, including embedded settings. | 5d |
| WP-16 | Tier app roots | Each adapter implements `buildApp` (ShadApp, MixScope, Material themes) without exporting underlayers. | adapter packages | WP-05, WP-15 | `DsApp` starts every tier; theme and contrast work. | 3d |
| WP-17 | Deprecated aliases | Typedefs and forwarding widgets for old names, with deprecation messages. | `packages/ds_contract/lib/compat.dart`, tier libraries | WP-15, WP-16 | Old names compile with deprecation warnings and forward behaviour. | 3d |
| WP-18 | Data-driven fixes | `lib/fix_data.yaml` and fixture verifying `dart fix`. | `lib/fix_data.yaml`, fixtures | WP-17 | `dart fix` renames supported old APIs in the fixture. | 3d |
| WP-19 | Examples | Widgetbook and showcase use the facade and switch tier by `DS_TIER` or startup configuration. | `examples/**` | WP-16, WP-17 | Examples build for four tiers without underlayer imports. | 3d |
| WP-20 | MCP review | Rewrite MCP tools, instructions, prompts, skills, starter snippets and package docs around the v2 contract, in TypeScript; add migration guide tool. The Go rewrite is v3. | `mcp-server/**`, `AGENTS.md`, `skills/**` | WP-17, WP-18 | Live-style checks show contract names and migration mapping. See MCP_REVIEW.md. | 5d |
| WP-21 | Conformance completion and goldens | Full suite, goldens on Linux, accessibility checks, release gate. | `packages/ds_conformance/**`, CI | WP-10 to WP-16 | All tiers pass; CI blocks on failure. | 4d |
| WP-22 | v2.0 release | Changelog, versions, migration notes, merge plan to main. | docs, pubspecs | WP-18 to WP-21 | Release checklist complete. | 1d |

Total estimate: 81 engineer-days.

## Component assignment

Every canonical component in CONTRACT.md belongs to exactly one group.

| Group | Packages | Components |
| --- | --- | --- |
| Buttons and fields, per tier | WP-06 to WP-09 | DsButton, DsIconButton, DsTextField, DsCheckbox, DsRadio, DsSwitch, DsSelect |
| Remaining tier-rendered components | WP-10 to WP-13 | DsLabel, DsChip, DsBadge, DsAvatar, DsTooltip, DsDivider, DsSpinner, DsProgressBar, DsFab, DsRadioGroup, DsSegmentedControl, DsTabs, DsAccordion, DsDisclosureRow, DsCard, DsAlert, DsBreadcrumbs, DsMenu, DsToast, DsModal, DsTable, DsDateTimePicker |
| Shared custom-painted components | WP-14 | Charts and DsChartLegend, DsFileDrop, DsSkeleton, DsPagination, DsStepper, DsQuantityStepper ("steppers" means both), DsTimeline, DsCarousel, DsDisclosureChevron, DsIconBadge, DsThemeToolbar |
| Composites, shells and templates built only from contract components | WP-15 | DsFilterBar, DsMetricCard, DsModuleCard, navigation (side navigation, rail, breadcrumbs container usage), feedback states, DsAppShell, DsAdminShell, page templates |

When a tier-rendered component in WP-10 to WP-13 has no native underlayer widget, the adapter fills the gap as described in CAPABILITY_MATRIX.md; it does not move to WP-14.

## Parallelism

- Phase 1: WP-02, WP-03, WP-04 and WP-05 can run in parallel after WP-01.
- Phase 2: WP-06, WP-07, WP-08 and WP-09 run in parallel, one implementer per tier.
- Phase 3: WP-10 to WP-13 run in parallel, and each can continue from the same tier owner.
- WP-14 can run in parallel with phases 2 and 3.
- Suggested team: 4 implementers, one per tier, plus the tech lead reviewing. A fifth implementer can take WP-14 and later WP-19.

## Critical path

WP-01 (4) -> WP-02 (3) -> WP-07 or WP-08 (5) -> WP-11 or WP-12 (5) -> WP-15 (5) -> WP-16 (3) -> WP-17 (3) -> WP-18 (3) -> WP-21 (4) -> WP-22 (1).

Critical path length: 36 engineer-days. WP-20 can overlap WP-18 and WP-21 if the contract is frozen, but it depends on aliases and fixes for migration content.

## Decisions

These are final. Implementers should not treat them as open.

1. Apps depend only on the facade package `ds`. The four tier packages keep their names and become adapter packages.
2. In v2, `DsSelect` defaults to `DsFieldStyle.outlined`, aligned with `DsTextField`. This is a visual default change, recorded in MIGRATION.md.
3. Density is a generic `DsApp` option, `DsDensity`, honoured by every tier, not a Material-only option.
4. In v2.0, the tier packages re-export the deprecated aliases, so old imports keep compiling, without exporting underlayers.
5. Adapters use the underlayer's native widget whenever it meets the contract. Custom painting is allowed only to fill gaps, and each case is documented in CAPABILITY_MATRIX.md.
6. The v2 MCP review (WP-20) stays in TypeScript. In v3, the MCP servers are rewritten in Go ([leandromsales/bot-design-system#24](https://github.com/leandromsales/bot-design-system/issues/24)).
