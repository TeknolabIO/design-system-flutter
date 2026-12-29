# Architecture

Status: v2 design. Decisions below are final. Not implemented.

## 1. Goals and constraints

- One public component contract. A screen written against the contract compiles and behaves the same in every tier.
- Underlayers are implementation details: `shadcn_ui` 0.61.2, Flutter Material 3, Mix 2.5.0 with Remix 0.2.0, and our own starter painting.
- Tier selection happens once, at startup.
- Behaviour is defined by the contract and enforced above the underlayer. Appearance is owned by the tier.
- The design must be implementable in parallel by people who did not write it, so ownership boundaries follow packages and files.

## 2. Current dependency graph (v1)

```
ds_tokens
   ^
ds_foundation  (catalog, painted with DsPaint from DsCatalogScope look)
   ^
ds_starter     (DsButton, DsTextField, DsCard, DsAdminShell, states, login, onboarding)
   ^        ^
ds_shadcn   ds_material
   ^
  apps

ds_mix -> ds_foundation, ds_starter, mix, remix
```

Public leaks:

| Package | Re-exports |
| --- | --- |
| ds_shadcn | `package:shadcn_ui/shadcn_ui.dart` |
| ds_mix | `package:mix/mix.dart`, `package:remix/remix.dart` |

Every tier also re-exports `ds_tokens`, and the tiers above starter re-export `ds_starter`, which re-exports `ds_foundation`.

## 3. v2 package layout

```
ds_tokens                 tokens, BrandConfig, contrast. No widgets.
   ^
ds_contract               THE public component API: canonical widgets, behaviour,
                          semantics, sizes, DsApp, DsTier, renderer interfaces.
                          Depends only on ds_tokens and Flutter.
   ^
ds_adapter_support        shared gap-filling helpers used by adapters
                          (disabled wrapper, focus ring, loading overlay,
                          field chrome for label/helper/error). Not exported to apps.
   ^        ^        ^        ^
ds_starter  ds_shadcn  ds_mix  ds_material      adapter packages
   \        |        |        /
    \       |        |       /
          ds  (facade)        exports ds_contract + ds_tokens,
                              and dsStarterTier, dsShadcnTier, dsMixTier, dsMaterialTier.
                              Does not export adapters' internals or underlayers.
```

Rules:

1. Apps depend on `ds` only (plus Flutter). They import `package:ds/ds.dart`.
2. `ds_contract` must not depend on any adapter or underlayer.
3. An adapter depends on `ds_contract`, `ds_adapter_support`, `ds_tokens` and at most one underlayer family:
   - `ds_starter`: no underlayer package beyond Flutter Material.
   - `ds_shadcn`: `shadcn_ui`.
   - `ds_mix`: `mix`, `remix`.
   - `ds_material`: Flutter Material.
4. Adapters never depend on each other. Shared painting that is not an underlayer lives in `ds_adapter_support` or in the starter adapter and is reused only through `ds_adapter_support`.
5. `ds_foundation` is retired as a public package. Its catalog widgets move into `ds_contract` as contract widgets whose `build` delegates to the registered renderer. Its painters that remain the starter look move into `ds_starter`.
6. No public library exports `package:shadcn_ui`, `package:mix`, `package:remix`, or an adapter library.

Decision: apps depend only on the facade package `ds`. The four tier packages keep their names and become adapter packages ([ADR 0001](adr/0001-package-layout.md), [ADR 0002](adr/0002-facade-package.md)). In v2.0 those tier packages re-export the facade and the deprecated aliases, so existing imports keep compiling, and they do not export underlayers.

## 4. Contract widgets and renderers

Each canonical widget is declared once, in `ds_contract`. It owns:

- the public constructor and parameter defaults;
- behaviour that must be identical across tiers: ignoring input when disabled, read-only or loading; keyboard activation; focus traversal; semantics;
- layout that is part of the contract, such as label, helper and error placement when the contract fixes it.

It does not paint. `build` reads the current tier and calls a renderer:

```dart
// Illustrative. Not the skeleton.
class DsButton extends StatelessWidget {
  const DsButton({super.key, required this.label, this.onPressed, this.variant = DsButtonVariant.primary, this.loading = false, /* ... */});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final props = DsButtonProps(
      label: label,
      variant: variant,
      loading: loading,
      enabled: enabled,
      onPressed: enabled ? onPressed : null,
      // ...
    );
    return DsTierScope.of(context).renderers.button.build(context, props);
  }
}
```

A renderer is an interface per component or per component family:

```dart
abstract interface class DsButtonRenderer {
  Widget build(BuildContext context, DsButtonProps props);
}
```

`DsButtonProps` is an immutable data object defined by the contract. It carries resolved state, so a renderer never re-decides whether the control is enabled. Renderers receive callbacks that the contract has already guarded.

Families may share one renderer interface when they share structure, for example `DsFieldChromeRenderer` for label, helper and error around text fields and selects. Keep one interface per canonical component unless sharing removes duplication without coupling unrelated components.

## 5. Tier registration

```dart
abstract interface class DsTier {
  String get id; // 'starter' | 'shadcn' | 'mix' | 'material'
  DsRendererRegistry get renderers;
  Widget buildApp(BuildContext context, DsAppConfig config);
}
```

- Each adapter package exposes a factory that returns its `DsTier`: `dsStarterTier()`, `dsShadcnTier()`, `dsMixTier()`, `dsMaterialTier()`. The facade re-exports those four functions and nothing else from the adapters.
- `DsApp` installs the tier's app root (for shadcn, a `ShadApp` underneath; otherwise `MaterialApp`), the token theme, and a `DsTierScope` that holds the registry.
- `DsTierScope` is an `InheritedWidget`. Contract widgets look up renderers there. If no scope exists, the contract throws a clear error telling the developer to wrap the app in `DsApp`. Tests install a scope directly.
- A subtree may override the tier with `DsTierScope(tier: ...)` for previews such as Widgetbook. Apps do not need this.

```dart
import 'package:ds/ds.dart';

void main() {
  runApp(DsApp(
    tier: dsShadcnTier(), // the only line that changes when switching tier
    brand: brand,
    home: const HomePage(),
  ));
}
```

`DS_TIER` remains a build-time option for examples and Widgetbook:

```dart
DsTier tierFromEnvironment() => switch (const String.fromEnvironment('DS_TIER', defaultValue: 'shadcn')) {
  'starter' => dsStarterTier(),
  'mix' => dsMixTier(),
  'material' => dsMaterialTier(),
  _ => dsShadcnTier(),
};
```

The default tier stays `shadcn`, matching the current official default.

Because the facade references all four tier factories only when the app calls them, an app that calls one factory can still pull the other adapters into the build unless the factories are separated so tree shaking can drop them. Dart tree shaking removes unused declarations, but only if nothing reachable references them. The facade therefore exposes each factory from the same library only if measurement shows unused adapters are dropped; otherwise each factory is exported through a small library that the facade re-exports with `show`, and the release checklist records the compiled size per tier. This is an implementation check, not an API question. See [ADR 0002](adr/0002-facade-package.md).

## 6. Filling capability gaps

The contract behaviour is enforced in three layers, in this order:

1. **Contract guard.** The contract widget normalizes state before calling the renderer. Disabled, read-only and loading controls receive `onPressed: null` / no change callbacks, and semantics `enabled: false`. This guarantees behaviour even if an underlayer ignores a flag.
2. **Adapter mapping.** The adapter maps contract props to the underlayer widget. Native support is used when the underlayer has it, for example `enabled` on `ShadButton`, `ShadInput`, `RemixButton`, Material buttons, and `readOnly` on `ShadInput` and `RemixTextField`.
3. **Gap wrapper.** When the underlayer lacks the capability or renders it differently from the contract, `ds_adapter_support` wraps the underlayer result:
   - `DsDisabledTreatment`: blocks pointer, keyboard and focus, applies the tier's disabled appearance if the underlayer has none, sets the forbidden cursor where the contract requires it.
   - `DsFocusRing`: draws the contract focus indicator when the underlayer has none or it is not visible in high contrast.
   - `DsLoadingOverlay`: replaces or covers content with the tier spinner and blocks activation.
   - `DsFieldChrome`: label, helper text and error text with the contract placement, used when the underlayer input has no label slot (for example `ShadInput` has a placeholder but the floating or above label is supplied by the form field or by our chrome).
   - `DsSemantics`: applies the contract semantics when the underlayer exposes incomplete semantics.

A gap wrapper must not change layout in a way that breaks alignment promised by the contract, such as equal heights of `DsTextField` and outlined `DsSelect`.

Adapters use the underlayer's native widget whenever that widget meets the contract. Custom painting is allowed only to fill a gap: the underlayer has no suitable widget, or its widget cannot meet the contract even with a gap wrapper. Each custom-painted case is documented in [CAPABILITY_MATRIX.md](CAPABILITY_MATRIX.md). Custom painting stays hidden behind the contract.

## 7. Behaviour versus appearance

| Owned by the contract | Owned by the tier |
| --- | --- |
| Parameter names, types and defaults | Colors, borders, radii, shadows, typography details |
| Enabled, disabled, readOnly, loading, error, selected | How those states look |
| Keyboard activation and focus order | Focus ring appearance, within visibility requirements |
| Semantics roles, labels, states | None |
| Size steps `sm`, `md`, `lg` and their minimum hit targets | Exact heights per size, within the contract minimums |
| Relative alignment rules stated in the contract (for example outlined select and text field share height) | Absolute visual style |

Tier appearance differences that change measured size are allowed only when the contract does not promise a size. Where the contract promises alignment, conformance tests compare sizes across components inside one tier, not across tiers.

## 8. Dependency enforcement

A checker, `tool/check_boundaries`, runs in CI on `v2` and later on `main`:

1. Parse library files and fail if any public library of `ds`, `ds_contract` or an adapter exports `package:shadcn_ui`, `package:mix` or `package:remix`, directly or through another export.
2. Fail if `ds_contract` depends on an adapter or an underlayer.
3. Fail if an adapter depends on another adapter.
4. Fail if files under `examples/` import an underlayer or an adapter package directly, once examples are migrated.
5. Optionally scan a consuming app the same way.

The checker is specified in WP-03. Until adapters exist, it only checks the skeleton.

## 8a. Density

`DsApp` takes `density`, of type `DsDensity` (`comfortable`, `standard`, `compact`), default `DsDensity.comfortable`. Every tier honours it by adjusting control padding and heights through its adapter. Density must not break alignment rules inside a tier, including equal height of `DsTextField` and outlined `DsSelect`. The old Material-only `DsMaterialPreset.highContrast` is not a density: high contrast stays `DsContrastMode.high`.

## 9. Versioning

- v2.0: contract plus deprecated aliases. Aliases live in `ds_contract` and are exported by the facade `ds`. The tier packages `ds_starter`, `ds_shadcn`, `ds_mix` and `ds_material` re-export those aliases, so old imports keep compiling. Each alias has `@Deprecated('Use DsButton instead. Removed in v3.0.')`.
- v3.0: aliases removed after consuming apps, starting with MyHarness, have migrated. The tier-package compatibility re-exports are removed with them. The MCP servers are rewritten in Go as part of v3 ([leandromsales/bot-design-system#24](https://github.com/leandromsales/bot-design-system/issues/24)). The v2 MCP review stays in TypeScript.
- Underlayer versions are pinned by the adapter packages. Upgrading an underlayer must pass the conformance suite.

## 10. References

- Headless and contract-first component design: behaviour and accessibility separated from appearance, as in headless libraries (Radix UI, React Aria) and in shadcn/ui's split between primitives and styled components.
- Adapter and bridge patterns: a stable interface translated to a varying implementation (Gamma et al., Design Patterns: Adapter, Bridge).
- Flutter `ThemeExtension` and inherited themes as the existing token channel.
- Dart data-driven fixes: `dart fix` with `lib/fix_data.yaml`.
