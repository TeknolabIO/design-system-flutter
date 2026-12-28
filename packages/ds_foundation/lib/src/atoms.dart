import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'look.dart';

enum DsIconButtonVariant { ghost, outline, filled }

/// Square icon-only action.
class DsIconButton extends StatelessWidget {
  const DsIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = DsIconButtonVariant.ghost,
    this.tone = DsTone.neutral,
    this.size,
    this.iconSize = 18,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final DsIconButtonVariant variant;
  final DsTone tone;
  final double? size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final enabled = onPressed != null;
    final color = tone == DsTone.neutral ? paint.colors.ink : paint.tone(tone);
    final bg = switch (variant) {
      DsIconButtonVariant.filled =>
        enabled ? paint.colors.primary : paint.colors.primary.withValues(alpha: 0.45),
      DsIconButtonVariant.outline =>
        enabled ? paint.colors.surface : paint.colors.surface.withValues(alpha: 0.72),
      DsIconButtonVariant.ghost => Colors.transparent,
    };
    final fg = variant == DsIconButtonVariant.filled ? paint.colors.onPrimary : color;
    final disabledAlpha = paint.colors.isDark ? 0.52 : 0.42;
    final resolvedFg = enabled ? fg : fg.withValues(alpha: disabledAlpha);
    final resolvedBorder = enabled
        ? paint.colors.border
        : paint.colors.border.withValues(alpha: 0.65);
    final boxSize = size ?? paint.controlHeight;

    final button = Material(
      color: bg,
      elevation: variant == DsIconButtonVariant.filled && enabled ? paint.elevation : 0,
      shape: RoundedRectangleBorder(
        borderRadius: paint.controlShape,
        side: variant == DsIconButtonVariant.outline
            ? BorderSide(color: resolvedBorder, width: paint.borderWidth)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: paint.controlShape,
        hoverColor: paint.colors.ink.withValues(alpha: dsOpacity.hover),
        child: SizedBox(
          width: boxSize,
          height: boxSize,
          child: Center(
            child: Icon(icon, size: iconSize, color: resolvedFg),
          ),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Floating action button styled by the ambient tier look.
class DsFab extends StatelessWidget {
  const DsFab({
    super.key,
    required this.icon,
    this.label,
    this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final radius = paint.look == DsVisualLook.material || paint.look == DsVisualLook.mix
        ? paint.brand.radii.lg
        : paint.radius;
    final child = Material(
      color: paint.colors.primary,
      elevation: paint.look == DsVisualLook.shadcn ? 0 : 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(label == null ? 999 : radius),
        side: paint.colors.isHighContrast
            ? BorderSide(color: paint.colors.ink, width: paint.borderWidth)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? 14 : paint.brand.spacing.md,
            vertical: 14,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: paint.colors.onPrimary),
              if (label != null) ...[
                SizedBox(width: paint.brand.spacing.sm),
                Text(label!, style: TextStyle(color: paint.colors.onPrimary, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
      ),
    );
    if (tooltip == null) return child;
    return Tooltip(message: tooltip!, child: child);
  }
}

enum DsCatalogButtonVariant { primary, secondary, outline, ghost, destructive }

enum DsCatalogButtonSize { sm, md }

/// Labeled action button of the shared catalog, styled by the ambient tier look.
///
/// Use it inside ds_foundation templates and organisms, which cannot depend on
/// the starter tier's DsButton. Every tier exports it through ds_foundation.
/// [leading] accepts any widget (for example a brand logo); [icon] is a
/// shorthand for an [IconData]. When both are set, [leading] wins.
class DsCatalogButton extends StatelessWidget {
  const DsCatalogButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = DsCatalogButtonVariant.primary,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.loading = false,
    this.size = DsCatalogButtonSize.md,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final DsCatalogButtonVariant variant;
  final IconData? icon;
  final Widget? leading;
  final IconData? trailingIcon;
  final bool loading;
  final DsCatalogButtonSize size;

  /// Stretch the button to the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final enabled = onPressed != null && !loading;
    final colors = paint.colors;
    final disabledAlpha = colors.isDark ? 0.52 : 0.42;

    final Color bg;
    final Color fg;
    final Color border;
    switch (variant) {
      case DsCatalogButtonVariant.primary:
        bg = colors.primary;
        fg = colors.onPrimary;
        border = colors.isHighContrast ? colors.ink : colors.primary;
      case DsCatalogButtonVariant.secondary:
        bg = paint.soft(DsTone.secondary);
        fg = colors.isDark ? colors.ink : colors.secondary;
        border = colors.isHighContrast ? colors.ink : Colors.transparent;
      case DsCatalogButtonVariant.outline:
        bg = colors.surface;
        fg = colors.ink;
        border = colors.border;
      case DsCatalogButtonVariant.ghost:
        bg = Colors.transparent;
        fg = colors.ink;
        border = Colors.transparent;
      case DsCatalogButtonVariant.destructive:
        bg = colors.danger;
        fg = Colors.white;
        border = colors.isHighContrast ? colors.ink : colors.danger;
    }
    final interactive = onPressed != null;
    final resolvedFg = interactive ? fg : fg.withValues(alpha: disabledAlpha);
    final resolvedBg = interactive || variant == DsCatalogButtonVariant.ghost
        ? bg
        : bg.withValues(alpha: variant == DsCatalogButtonVariant.outline ? 0.72 : 0.5);
    final resolvedBorder = interactive ? border : border.withValues(alpha: border.a * 0.65);

    final small = size == DsCatalogButtonSize.sm;
    final height = small ? paint.controlHeight - 6 : paint.controlHeight;
    final iconSize = small ? 16.0 : 18.0;
    final gap = small ? 6.0 : paint.brand.spacing.sm;
    final horizontal = small ? 10.0 : 14.0;
    final radius = paint.controlShape;

    final Widget? lead = leading ?? (icon == null ? null : Icon(icon));
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: iconSize - 2,
            height: iconSize - 2,
            child: CircularProgressIndicator(strokeWidth: 2, color: resolvedFg),
          ),
          SizedBox(width: gap),
        ] else if (lead != null) ...[
          SizedBox.square(
            dimension: iconSize,
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: IconTheme.merge(
                  data: IconThemeData(size: iconSize, color: resolvedFg),
                  child: lead,
                ),
              ),
            ),
          ),
          SizedBox(width: gap),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: resolvedFg,
              fontSize: small ? 12.5 : 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
        if (trailingIcon != null) ...[
          SizedBox(width: gap),
          Icon(trailingIcon, size: iconSize, color: resolvedFg),
        ],
      ],
    );

    final button = Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: resolvedBg,
        elevation: variant == DsCatalogButtonVariant.primary && interactive ? paint.elevation : 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: resolvedBorder == Colors.transparent
              ? BorderSide.none
              : BorderSide(color: resolvedBorder, width: paint.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: radius,
          hoverColor: fg.withValues(alpha: dsOpacity.hover + 0.02),
          focusColor: paint.colors.focus.withValues(alpha: 0.16),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: SizedBox(
              height: height,
              child: Center(
                widthFactor: expand ? null : 1,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
    return button;
  }
}

class DsCheckbox extends StatelessWidget {
  const DsCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.tristate = false,
    this.enabled = true,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final bool tristate;

  /// When false, the checkbox is muted and ignores taps even if [onChanged] is set.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final onChanged = enabled ? this.onChanged : null;
    final box = Checkbox(
      value: value,
      tristate: tristate,
      onChanged: onChanged,
      side: BorderSide(color: paint.colors.border, width: paint.borderWidth),
      fillColor: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        if (states.contains(WidgetState.selected)) {
          return disabled ? paint.colors.muted.withValues(alpha: 0.45) : paint.colors.primary;
        }
        return disabled ? paint.colors.muted.withValues(alpha: 0.12) : paint.colors.surface;
      }),
      checkColor: enabled ? paint.colors.onPrimary : paint.colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(paint.look == DsVisualLook.shadcn ? 4 : 6)),
    );
    if (label == null) return box;
    return InkWell(
      onTap: onChanged == null
          ? null
          : () => onChanged(tristate ? (value == true ? false : true) : !(value ?? false)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          box,
          DsLabel(text: label!, disabled: !enabled),
        ],
      ),
    );
  }
}

class DsRadio<T> extends StatelessWidget {
  const DsRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.label,
    this.enabled = true,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;

  /// When false, the radio is muted and ignores taps even if [onChanged] is set.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final onChanged = enabled ? this.onChanged : null;
    final radio = Radio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      fillColor: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        if (states.contains(WidgetState.selected)) {
          return disabled ? paint.colors.muted.withValues(alpha: 0.55) : paint.colors.primary;
        }
        return disabled ? paint.colors.border.withValues(alpha: 0.6) : paint.colors.border;
      }),
    );
    if (label == null) return radio;
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [radio, DsLabel(text: label!, disabled: !enabled)],
      ),
    );
  }
}

class DsSwitch extends StatelessWidget {
  const DsSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  /// When false, the switch is muted and ignores taps even if [onChanged] is set.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final control = Switch(
      value: value,
      onChanged: enabled ? onChanged : null,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return states.contains(WidgetState.selected)
              ? paint.colors.surface.withValues(alpha: 0.8)
              : paint.colors.muted.withValues(alpha: 0.6);
        }
        return states.contains(WidgetState.selected) ? paint.colors.onPrimary : paint.colors.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return states.contains(WidgetState.selected)
              ? paint.colors.primary.withValues(alpha: 0.35)
              : paint.colors.border.withValues(alpha: 0.5);
        }
        return states.contains(WidgetState.selected) ? paint.colors.primary : paint.colors.border;
      }),
      trackOutlineColor: WidgetStatePropertyAll(paint.colors.border),
    );
    if (label == null) return control;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [control, SizedBox(width: paint.brand.spacing.sm), DsLabel(text: label!, disabled: !enabled)],
    );
  }
}

class DsLabel extends StatelessWidget {
  const DsLabel({
    super.key,
    required this.text,
    this.requiredField = false,
    this.disabled = false,
  });

  final String text;
  final bool requiredField;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Text.rich(
      TextSpan(
        text: text,
        children: [
          if (requiredField)
            TextSpan(text: ' *', style: TextStyle(color: paint.colors.danger)),
        ],
      ),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: disabled
                ? paint.colors.muted.withValues(alpha: dsOpacity.disabled)
                : paint.colors.ink,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

enum DsChipKind { status, filter }

class DsChip extends StatelessWidget {
  const DsChip({
    super.key,
    required this.label,
    this.kind = DsChipKind.status,
    this.tone = DsTone.neutral,
    this.selected = false,
    this.icon,
    this.onSelected,
    this.onDeleted,
  });

  final String label;
  final DsChipKind kind;
  final DsTone tone;
  final bool selected;
  final IconData? icon;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final accent = paint.tone(tone);
    final filter = kind == DsChipKind.filter;
    final bg = filter && selected ? accent : paint.soft(tone);
    final fg = filter && selected ? paint.colors.onPrimary : accent;
    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(
          color: filter && !selected ? paint.colors.border : accent.withValues(alpha: paint.colors.isHighContrast ? 1 : 0.35),
          width: paint.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onSelected == null ? null : () => onSelected!(!selected),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm, vertical: paint.brand.spacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                SizedBox(width: paint.brand.spacing.xs),
              ],
              Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
              if (onDeleted != null) ...[
                SizedBox(width: paint.brand.spacing.xs),
                InkWell(
                  onTap: onDeleted,
                  child: Icon(Icons.close, size: 14, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DsStatusChip extends StatelessWidget {
  const DsStatusChip({
    super.key,
    required this.label,
    this.tone = DsTone.neutral,
  });

  final String label;
  final DsTone tone;

  @override
  Widget build(BuildContext context) {
    return DsChip(label: label, kind: DsChipKind.status, tone: tone);
  }
}

enum DsAvatarSize { sm, md, lg }

class DsIconBadge extends StatelessWidget {
  const DsIconBadge({
    super.key,
    required this.icon,
    this.tone = DsTone.primary,
    this.size = 36,
  });

  final IconData icon;
  final DsTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: paint.soft(tone),
        borderRadius: paint.shape,
        border: Border.all(color: paint.tone(tone).withValues(alpha: 0.4), width: paint.borderWidth),
      ),
      child: Icon(icon, size: size * 0.5, color: paint.tone(tone)),
    );
  }
}

class DsAvatar extends StatelessWidget {
  const DsAvatar({
    super.key,
    this.initials,
    this.image,
    this.size = DsAvatarSize.md,
    this.tone = DsTone.primary,
  });

  final String? initials;
  final ImageProvider? image;
  final DsAvatarSize size;
  final DsTone tone;

  double get _dimension => switch (size) {
        DsAvatarSize.sm => 28,
        DsAvatarSize.md => 40,
        DsAvatarSize.lg => 56,
      };

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final dimension = _dimension;
    return Container(
      width: dimension,
      height: dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: paint.soft(tone),
        shape: BoxShape.circle,
        border: Border.all(color: paint.colors.border, width: paint.borderWidth),
        image: image == null ? null : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image != null
          ? null
          : Text(
              (initials ?? '?').toUpperCase(),
              style: TextStyle(
                color: paint.tone(tone),
                fontWeight: FontWeight.w700,
                fontSize: dimension * 0.34,
              ),
            ),
    );
  }
}

class DsSkeleton extends StatefulWidget {
  const DsSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.lines = 1,
    this.circle = false,
  });

  final double? width;
  final double height;
  final int lines;
  final bool circle;

  @override
  State<DsSkeleton> createState() => _DsSkeletonState();
}

class _DsSkeletonState extends State<DsSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.35 + (_controller.value * 0.4);
        final color = paint.colors.border.withValues(alpha: alpha.clamp(0.2, 1));
        if (widget.circle) {
          return Container(
            width: widget.width ?? widget.height,
            height: widget.height,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.lines; i++) ...[
              if (i > 0) SizedBox(height: paint.brand.spacing.sm),
              Container(
                width: widget.lines > 1 && i == widget.lines - 1 ? (widget.width ?? 180) * 0.62 : widget.width,
                height: widget.height,
                decoration: BoxDecoration(color: color, borderRadius: paint.shape),
              ),
            ],
          ],
        );
      },
    );
  }
}

enum DsSpinnerSize { sm, md, lg }

class DsSpinner extends StatelessWidget {
  const DsSpinner({
    super.key,
    this.size = DsSpinnerSize.md,
    this.tone = DsTone.primary,
    this.label,
  });

  final DsSpinnerSize size;
  final DsTone tone;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final dimension = switch (size) {
      DsSpinnerSize.sm => 16.0,
      DsSpinnerSize.md => 24.0,
      DsSpinnerSize.lg => 36.0,
    };
    final spinner = SizedBox(
      width: dimension,
      height: dimension,
      child: CircularProgressIndicator(
        strokeWidth: size == DsSpinnerSize.sm ? 2 : 3,
        color: paint.tone(tone),
      ),
    );
    if (label == null) return spinner;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        spinner,
        SizedBox(width: paint.brand.spacing.sm),
        Text(label!, style: TextStyle(color: paint.colors.ink)),
      ],
    );
  }
}

class DsProgressBar extends StatelessWidget {
  const DsProgressBar({
    super.key,
    this.value,
    this.tone = DsTone.primary,
    this.label,
  });

  /// Null renders an indeterminate bar.
  final double? value;
  final DsTone tone;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(paint.brand.radii.pill),
      child: LinearProgressIndicator(
        value: value,
        minHeight: paint.colors.isHighContrast ? 10 : 8,
        color: paint.tone(tone),
        backgroundColor: paint.colors.border,
      ),
    );
    if (label == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label!, style: TextStyle(color: paint.colors.muted)),
        SizedBox(height: paint.brand.spacing.xs),
        bar,
      ],
    );
  }
}

class DsDisclosureChevron extends StatelessWidget {
  const DsDisclosureChevron({super.key, required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return AnimatedRotation(
      turns: expanded ? 0.5 : 0,
      duration: const Duration(milliseconds: 160),
      child: Icon(Icons.expand_more, color: paint.colors.muted),
    );
  }
}

class DsDisclosureRow extends StatelessWidget {
  const DsDisclosureRow({
    super.key,
    required this.title,
    required this.expanded,
    this.subtitle,
    this.leading,
    this.onToggle,
  });

  final String title;
  final String? subtitle;
  final bool expanded;
  final Widget? leading;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return InkWell(
      onTap: onToggle,
      borderRadius: paint.shape,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm, vertical: paint.brand.spacing.sm),
        child: Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: paint.brand.spacing.sm)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle!, style: TextStyle(color: paint.colors.muted, fontSize: 12)),
                ],
              ),
            ),
            DsDisclosureChevron(expanded: expanded),
          ],
        ),
      ),
    );
  }
}

/// Formal placeholder for a control that a screen proposal still lacks.
class DsCatalogGap extends StatelessWidget {
  const DsCatalogGap({
    super.key,
    required this.name,
    this.note,
  });

  final String name;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(paint.brand.spacing.md),
      decoration: BoxDecoration(
        color: paint.soft(DsTone.warning),
        borderRadius: paint.shape,
        border: Border.all(color: paint.colors.warning, width: paint.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Catalog gap: $name', style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700)),
          if (note != null) ...[
            SizedBox(height: paint.brand.spacing.xs),
            Text(note!, style: TextStyle(color: paint.colors.muted)),
          ],
        ],
      ),
    );
  }
}


/// Subtle horizontal or vertical divider with an optional centered label.
class DsDivider extends StatelessWidget {
  const DsDivider({
    super.key,
    this.label,
    this.vertical = false,
    this.height = 24,
  });

  final String? label;
  final bool vertical;
  final double height;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    if (vertical) {
      return SizedBox(
        height: height,
        child: VerticalDivider(
          width: paint.brand.spacing.md,
          thickness: paint.borderWidth,
          color: paint.colors.border,
        ),
      );
    }
    if (label == null || label!.isEmpty) {
      return Divider(
        height: 1,
        thickness: paint.borderWidth,
        color: paint.colors.border,
      );
    }
    return Row(
      children: [
        Expanded(
          child: Divider(
            height: 1,
            thickness: paint.borderWidth,
            color: paint.colors.border,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm + 2),
          child: Text(
            label!,
            style: TextStyle(
              color: paint.colors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            height: 1,
            thickness: paint.borderWidth,
            color: paint.colors.border,
          ),
        ),
      ],
    );
  }
}

/// Themed tooltip matching the active tier's surface, border and contrast mode.
class DsTooltip extends StatelessWidget {
  const DsTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = false,
  });

  final String message;
  final Widget child;
  final bool preferBelow;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final bg = paint.colors.isDark ? paint.colors.surface : paint.colors.ink;
    final fg = paint.colors.isDark ? paint.colors.ink : paint.colors.surface;
    return Tooltip(
      message: message,
      preferBelow: preferBelow,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: paint.controlShape,
        border: Border.all(
          color: paint.colors.isDark ? paint.colors.border : Colors.transparent,
          width: paint.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      textStyle: TextStyle(
        color: fg,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      child: child,
    );
  }
}
