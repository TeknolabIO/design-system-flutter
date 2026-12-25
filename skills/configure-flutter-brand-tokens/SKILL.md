---
name: configure-flutter-brand-tokens
description: Configure BrandConfig from basic brand inputs.
---

# Configure Flutter brand tokens

## Minimum inputs

- Brand name
- Primary color as `#RRGGBB`
- Secondary color as `#RRGGBB`
- Optional font family

## Restricted configuration

```dart
final brand = BrandConfig.basic(
  brandName: 'Acme Admin',
  primary: parseHexColor('#1D4ED8'),
  secondary: parseHexColor('#0F766E'),
);
```

Install it with `BrandTheme.light(brand)` and `BrandTheme.dark(brand)`, or with `DsStarterApp`.

## Full overrides

Only when the chosen tier allows broader customization, also set neutrals, semantic colors, spacing, radii and breakpoints through `BrandConfig` or `copyWith`.

## MCP helper

Call `generate_brand_tokens` with `brandName`, `primary`, `secondary` and optional `fontFamily`. Use the returned Dart snippet as the starting configuration.
