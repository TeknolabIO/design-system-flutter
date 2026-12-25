---
name: choose-flutter-tier
description: Interview the user and choose a Flutter design-system tier.
---

# Choose a Flutter tier

Use this skill before adding dependencies.

## Questions

1. Is the app an admin tool, a dashboard, or another Flutter product?
2. Which line does the user prefer?
   - Restricted and ready-made: `ds_starter`.
   - Minimalist: `ds_shadcn`.
   - Highly customizable: `ds_mix`.
   - Rapid Material 3: `ds_material`.
3. Should the project configure only brand name, primary color, secondary color and typography, or override the full token set?

## Decision

| Answer | Package |
| --- | --- |
| Wants ready screens and basic branding | `ds_starter` |
| Wants a minimal shadcn look | `ds_shadcn` |
| Wants bespoke primitives | `ds_mix` |
| Wants Material 3 quickly | `ds_material` |
| No preference | `ds_starter` |

Always include `ds_tokens`.

## Output

State the chosen package, the reason, and the next skill: `configure-flutter-brand-tokens`, then `apply-flutter-admin-shell` when the product has an admin shell.
