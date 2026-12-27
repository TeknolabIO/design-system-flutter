import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

/// Composable surface primitive. Callers may replace [style] entirely.
class DsMixSurface extends StatelessWidget {
  const DsMixSurface({
    super.key,
    required this.child,
    this.style,
  });

  final Widget child;
  final BoxStyler? style;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final resolved = style ??
        BoxStyler()
            .color(brand.neutrals.surface)
            .padding(EdgeInsetsMix.all(brand.spacing.md))
            .borderRadius(BorderRadiusMix.circular(brand.radii.md));
    return Box(style: resolved, child: child);
  }
}

/// Composable action primitive. The style is fully overridable.
class DsMixButton extends StatelessWidget {
  const DsMixButton({
    super.key,
    required this.label,
    this.onPressed,
    this.style,
    this.icon,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final BoxStyler? style;

  /// Optional icon shown before [label]. Ignored when [leading] is set.
  final IconData? icon;

  /// Optional widget shown before [label], such as a brand logo.
  /// Sized to 18 px and vertically centered, matching [icon].
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final resolved = style ??
        BoxStyler()
            .color(brand.primary)
            .padding(EdgeInsetsMix.symmetric(
              horizontal: brand.spacing.md,
              vertical: brand.spacing.sm,
            ))
            .borderRadius(BorderRadiusMix.circular(brand.radii.md));
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Box(
          style: resolved,
          child: leading == null && icon == null
              ? Text(
                  label,
                  style: const TextStyle(color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: IconTheme.merge(
                            data: const IconThemeData(size: 18, color: Colors.white),
                            child: leading ?? Icon(icon, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: brand.spacing.sm),
                    Text(
                      label,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
