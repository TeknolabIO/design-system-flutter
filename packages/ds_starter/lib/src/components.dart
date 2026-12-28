import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

enum DsButtonVariant { primary, secondary, outline, ghost, destructive }

/// Opinionated button. Visuals come from the ambient [BrandConfig].
class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.leading,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;

  /// Optional icon shown before [label]. Ignored when [leading] is set.
  final IconData? icon;

  /// Optional widget shown before [label], sized and aligned like [icon].
  ///
  /// Use it for brand logos (GitHub, Google) or any custom mark that is not an
  /// [IconData]. Takes precedence over [icon].
  final Widget? leading;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final child = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null || icon != null) ...[
                SizedBox.square(
                  dimension: 18,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: IconTheme.merge(
                        data: const IconThemeData(size: 18),
                        child: leading ?? Icon(icon, size: 18),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: brand.spacing.sm),
              ],
              Text(label),
            ],
          );

    final radius = BorderRadius.circular(brand.radii.md);
    switch (variant) {
      case DsButtonVariant.primary:
        return FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: brand.primary,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );
      case DsButtonVariant.secondary:
        return FilledButton.tonal(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            foregroundColor: brand.secondary,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );
      case DsButtonVariant.outline:
        return OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: brand.primary,
            side: BorderSide(color: brand.primary),
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );
      case DsButtonVariant.ghost:
        return TextButton(
          onPressed: loading ? null : onPressed,
          child: child,
        );
      case DsButtonVariant.destructive:
        return FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: brand.semantic.danger,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: child,
        );
    }
  }
}

/// Labeled text field with helper and error text.
///
/// [enabled] false shows a muted field that cannot be focused or edited.
/// [readOnly] keeps the normal look but blocks edits while the text stays
/// selectable and copyable. Set [maxLines] above 1 (or null for unlimited
/// growth) for a multiline field with a multiline keyboard and newline action.
class DsTextField extends StatelessWidget {
  const DsTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.onSubmitted,
    this.suffix,
    this.autofillHints,
    this.enabled = true,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.textInputAction,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final Iterable<String>? autofillHints;

  /// When false, the field is muted, cannot be focused and ignores input.
  final bool enabled;

  /// When true, the field keeps its normal look and focus but cannot be edited.
  /// The text can still be selected and copied.
  final bool readOnly;

  /// Minimum visible lines for a multiline field.
  final int? minLines;

  /// Maximum visible lines. Defaults to 1 (single line). Null lets the field
  /// grow with its content.
  final int? maxLines;

  /// Input action. Defaults to newline when the field is multiline.
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final multiline = !obscureText &&
        (maxLines == null || maxLines! > 1 || (minLines ?? 1) > 1);
    final muted = theme.disabledColor;
    return TextField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      obscureText: obscureText,
      minLines: obscureText ? null : minLines,
      maxLines: obscureText ? 1 : maxLines,
      keyboardType: keyboardType ?? (multiline ? TextInputType.multiline : null),
      textInputAction: textInputAction ?? (multiline ? TextInputAction.newline : null),
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      autofillHints: autofillHints,
      mouseCursor: enabled ? null : SystemMouseCursors.forbidden,
      style: enabled ? null : TextStyle(color: muted),
      decoration: InputDecoration(
        enabled: enabled,
        labelText: label,
        hintText: hint,
        helperText: helper,
        errorText: errorText,
        suffixIcon: suffix,
        labelStyle: enabled ? null : TextStyle(color: muted),
        filled: enabled ? null : true,
        fillColor: enabled ? null : muted.withValues(alpha: 0.06),
      ),
    );
  }
}

/// Surface card used by dashboards.
class DsCard extends StatelessWidget {
  const DsCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final content = Padding(
      padding: padding ?? EdgeInsets.all(brand.spacing.md),
      child: child,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// KPI tile.
class DsStatCard extends StatelessWidget {
  const DsStatCard({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.icon,
  });

  final String label;
  final String value;
  final String? delta;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final theme = Theme.of(context);
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: theme.textTheme.labelLarge),
              ),
              if (icon != null) Icon(icon, color: brand.secondary),
            ],
          ),
          SizedBox(height: brand.spacing.sm),
          Text(value, style: theme.textTheme.headlineSmall),
          if (delta != null) ...[
            SizedBox(height: brand.spacing.xs),
            Text(
              delta!,
              style: theme.textTheme.bodySmall?.copyWith(color: brand.secondary),
            ),
          ],
        ],
      ),
    );
  }
}

enum DsBadgeTone { neutral, success, warning, danger, info }

class DsBadge extends StatelessWidget {
  const DsBadge({
    super.key,
    required this.label,
    this.tone = DsBadgeTone.neutral,
  });

  final String label;
  final DsBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final color = switch (tone) {
      DsBadgeTone.neutral => brand.neutrals.muted,
      DsBadgeTone.success => brand.semantic.success,
      DsBadgeTone.warning => brand.semantic.warning,
      DsBadgeTone.danger => brand.semantic.danger,
      DsBadgeTone.info => brand.semantic.info,
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: brand.spacing.sm,
        vertical: brand.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(brand.radii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

/// Simple data table for admin lists.
class DsDataTable extends StatelessWidget {
  const DsDataTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  final List<String> columns;
  final List<List<Widget>> rows;

  @override
  Widget build(BuildContext context) {
    return DsCard(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            for (final column in columns) DataColumn(label: Text(column)),
          ],
          rows: [
            for (final row in rows)
              DataRow(
                cells: [for (final cell in row) DataCell(cell)],
              ),
          ],
        ),
      ),
    );
  }
}
