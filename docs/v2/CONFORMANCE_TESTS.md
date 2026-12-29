# Conformance tests

Status: design. Not implemented.

## Purpose

One shared suite proves that every tier adapter honours the contract. A failure in any tier blocks the v2 release.

## Harness

- Package: `packages/ds_conformance`, dev-only, depending on `ds_contract`, `ds` and the adapters.
- Entry point: `runDsConformanceSuite(DsTier tier)`.
- Each adapter has a small test file that calls the shared suite with its tier. The assertions live only in the shared suite.
- The suite pumps contract widgets inside `DsTierScope` and the tier app root, so it tests the same path apps use.

```dart
void main() {
  runDsConformanceSuite(dsShadcnTier());
}
```

## What every interactive component must prove

1. Renders with required parameters only.
2. `enabled: false` blocks tap, keyboard activation and semantic activation.
3. A null callback disables the control.
4. Disabled semantics include `enabled: false`.
5. Focus can reach the control when enabled, and focus is visible (checked by golden or by focus-highlight state where reliable).
6. Keyboard activation works: Enter and Space where the contract requires them.
7. Semantics role and label match the contract.
8. Size steps keep the minimum hit target.

## Component-specific proofs

| Component | Proof |
| --- | --- |
| DsButton | loading blocks activation and keeps size; variants render; leading widget renders. |
| DsTextField | readOnly is focusable and not editable; disabled looks disabled; multiline grows; error text is shown and announced; helper text is shown. |
| DsSelect | outlined style has the same height, top and bottom as DsTextField in a Row, enabled and disabled, light and dark; helper and error text; disabled does not open the menu. |
| DsCheckbox | tristate cycles when enabled; disabled does not change. |
| DsSwitch, DsRadio, DsRadioGroup | value changes only when enabled; arrow keys move selection in groups. |
| DsTabs, DsSegmentedControl | selected state is announced; disabled does not change selection. |
| DsTable | loading, empty and ready states; sorting callback; pagination callback. |
| Overlays | Escape closes; focus returns to the opener. |
| Shells | same structure and callbacks in every tier; side navigation resize, hide and submenu behaviour. |

## Visual policy

- Behaviour tests are mandatory and deterministic.
- Golden tests are per tier, because appearance differs by tier. They cover default, disabled, focus, error and loading where applicable, in light and dark, and high contrast for components that change with contrast.
- Goldens are generated on Linux in CI to avoid platform font differences. A golden failure blocks release unless the change is an approved appearance change and the golden is updated in the same pull request.
- Cross-component alignment goldens or size assertions are per tier, not across tiers.

## Accessibility

- Use Flutter semantics matchers for role, label, enabled, checked and selected.
- Check contrast of text and focus indicators against the tier colors for normal and high contrast, using the existing contrast helpers where they apply.

## CI gate

- Job `conformance` runs the shared suite for starter, shadcn, mix and material.
- Job `boundaries` runs the export checker.
- Job `goldens` runs golden tests on Linux.
- v2.0 cannot be released if any of these fail.
- The skeleton workflow on this branch only checks the inventory and the skeleton package. The gate is added by WP-04 and completed by WP-21.
