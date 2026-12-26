---
name: choose-flutter-tier
description: Interview the user and choose a Flutter design-system tier (defaults to ds_shadcn when unspecified).
---

# Choose a Flutter tier

Use this skill before adding dependencies.

## Official Default Rule

When a user simply asks to implement a dashboard or Flutter app (from their prompt or conversation context) **without naming a tier**, default to **`ds_shadcn`** (plus `ds_tokens`). It delivers a modern minimalist `shadcn_ui` interface with `ShadApp`, `ShadcnBrandBridge`, `ShadcnAdminShellAdapter`, Login, Onboarding, responsive navigation, and `BrandConfig` color customization.

## Questions (when interviewing)

1. Is the app an admin tool, a dashboard, or another Flutter product?
2. Which line does the user prefer?
   - Minimalist (**default**): `ds_shadcn`.
   - Restricted and ready-made: `ds_starter`.
   - Highly customizable: `ds_mix`.
   - Rapid Material 3: `ds_material`.
3. Should the project configure only brand name, primary color, secondary color and typography, or override the full token set?

## Decision

| Answer | Package |
| --- | --- |
| No preference / user did not specify a tier | `ds_shadcn` (**default**) |
| Wants a minimal shadcn look | `ds_shadcn` |
| Wants restricted fixed screens and basic branding only | `ds_starter` |
| Wants bespoke primitives and full token overrides | `ds_mix` |
| Wants Material 3 quickly | `ds_material` |

Always include `ds_tokens`.

## Output

State the chosen package, the reason, and the next skill: `configure-flutter-brand-tokens`, then `apply-flutter-admin-shell` when the product has an admin shell.
