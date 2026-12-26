# ds_tokens

Shared brand tokens for every Flutter tier in this repository.

## What it provides

- BrandConfig: brand name, primary and secondary colors, neutral scale, semantic colors, typography, spacing, radii and breakpoints.
- BrandConfig.basic: the restricted entry point. A consuming project sets the brand name, primary color and secondary color, and optionally a font family.
- BrandTheme.light and BrandTheme.dark: Material 3 ThemeData builders that install a DsTokens ThemeExtension.
- context.brand and context.dsTokens: read tokens from the widget tree.

## Dependency

Use a path dependency on packages/ds_tokens from the chosen tier or from a consuming app that vendors this repository.

## Theme and contrast

- DsThemeMode: light, dark and system.
- DsContrastMode: normal and high.
- DsTone: semantic tones shared by chips, badges, metrics and charts.
- DsOpacity: disabled, muted, hover, pressed, overlay and soft steps.
- BrandConfig.resolveColors: resolves colors for a brightness and contrast combination.
