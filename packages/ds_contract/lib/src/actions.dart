part of '../ds_contract.dart';

class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.loading = false,
    this.size = DsSize.md,
    this.expand = false,
    this.enabled = true,
    this.tooltip,
  });
  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final Widget? icon;
  final Widget? leading;
  final IconData? trailingIcon;
  final bool loading;
  final DsSize size;
  final bool expand;
  final bool enabled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading && onPressed != null;
    return _control(
      enabled: active,
      label: label,
      button: true,
      loading: loading,
      activate: onPressed,
      child: DsTierScope.of(context).renderers.button.build(
        context,
        DsButtonProps(
          label: label,
          onPressed: active ? onPressed : null,
          variant: variant,
          icon: leading == null ? icon : null,
          leading: leading ?? icon,
          trailingIcon: trailingIcon,
          loading: loading,
          size: size,
          expand: expand,
          enabled: active,
          tooltip: tooltip,
        ),
      ),
    );
  }
}

@immutable
class DsButtonProps {
  const DsButtonProps({
    required this.label,
    required this.onPressed,
    required this.variant,
    required this.icon,
    required this.leading,
    required this.trailingIcon,
    required this.loading,
    required this.size,
    required this.expand,
    required this.enabled,
    required this.tooltip,
  });
  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final Widget? icon;
  final Widget? leading;
  final IconData? trailingIcon;
  final bool loading;
  final DsSize size;
  final bool expand;
  final bool enabled;
  final String? tooltip;
}

abstract interface class DsButtonRenderer {
  Widget build(BuildContext context, DsButtonProps props);
}

class DsIconButton extends StatelessWidget {
  const DsIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = DsIconButtonVariant.ghost,
    this.tone = DsTone.neutral,
    this.size = DsSize.md,
    this.enabled = true,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final DsIconButtonVariant variant;
  final DsTone tone;
  final DsSize size;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    assert(() {
      if (tooltip?.trim().isEmpty ?? true) {
        debugPrint('DsIconButton needs a tooltip for accessibility.');
      }
      return true;
    }());
    final active = enabled && onPressed != null;
    return _control(
      enabled: active,
      label: tooltip,
      button: true,
      activate: onPressed,
      child: DsTierScope.of(context).renderers.iconButton.build(
        context,
        DsIconButtonProps(
          icon: icon,
          onPressed: active ? onPressed : null,
          tooltip: tooltip,
          variant: variant,
          tone: tone,
          size: size,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsIconButtonProps {
  const DsIconButtonProps({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    required this.variant,
    required this.tone,
    required this.size,
    required this.enabled,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final DsIconButtonVariant variant;
  final DsTone tone;
  final DsSize size;
  final bool enabled;
}

abstract interface class DsIconButtonRenderer {
  Widget build(BuildContext context, DsIconButtonProps props);
}

class DsFab extends StatelessWidget {
  const DsFab({
    super.key,
    required this.icon,
    this.label,
    this.onPressed,
    this.tooltip,
    this.enabled = true,
  });
  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    assert(() {
      if ((tooltip?.trim().isEmpty ?? true) &&
          (label?.trim().isEmpty ?? true)) {
        debugPrint('DsFab needs a tooltip for accessibility.');
      }
      return true;
    }());
    final active = enabled && onPressed != null;
    return _control(
      enabled: active,
      label: label ?? tooltip,
      button: true,
      activate: onPressed,
      child: DsTierScope.of(context).renderers.fab.build(
        context,
        DsFabProps(
          icon: icon,
          label: label,
          onPressed: active ? onPressed : null,
          tooltip: tooltip,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsFabProps {
  const DsFabProps({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.tooltip,
    required this.enabled,
  });
  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool enabled;
}

abstract interface class DsFabRenderer {
  Widget build(BuildContext context, DsFabProps props);
}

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
    this.enabled = true,
  });
  final String label;
  final DsChipKind kind;
  final DsTone tone;
  final bool selected;
  final IconData? icon;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return _control(
      enabled: enabled,
      interactive: onSelected != null || onDeleted != null,
      label: label,
      selected: selected,
      child: DsTierScope.of(context).renderers.chip.build(
        context,
        DsChipProps(
          label: label,
          kind: kind,
          tone: tone,
          selected: selected,
          icon: icon,
          onSelected: enabled ? onSelected : null,
          onDeleted: enabled ? onDeleted : null,
          enabled: enabled,
        ),
      ),
    );
  }
}

@immutable
class DsChipProps {
  const DsChipProps({
    required this.label,
    required this.kind,
    required this.tone,
    required this.selected,
    required this.icon,
    required this.onSelected,
    required this.onDeleted,
    required this.enabled,
  });
  final String label;
  final DsChipKind kind;
  final DsTone tone;
  final bool selected;
  final IconData? icon;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final bool enabled;
}

abstract interface class DsChipRenderer {
  Widget build(BuildContext context, DsChipProps props);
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
  final bool expanded;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return _control(
      enabled: true,
      interactive: onToggle != null,
      label: title,
      expanded: expanded,
      button: onToggle != null,
      activate: onToggle,
      child: DsTierScope.of(context).renderers.disclosureRow.build(
        context,
        DsDisclosureRowProps(
          title: title,
          expanded: expanded,
          subtitle: subtitle,
          leading: leading,
          onToggle: onToggle,
          enabled: true,
        ),
      ),
    );
  }
}

@immutable
class DsDisclosureRowProps {
  const DsDisclosureRowProps({
    required this.title,
    required this.expanded,
    required this.subtitle,
    required this.leading,
    required this.onToggle,
    required this.enabled,
  });
  final String title;
  final bool expanded;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onToggle;
  final bool enabled;
}

abstract interface class DsDisclosureRowRenderer {
  Widget build(BuildContext context, DsDisclosureRowProps props);
}

class DsMenu extends StatelessWidget {
  const DsMenu({
    super.key,
    required this.items,
    this.icon = Icons.more_horiz,
    this.tooltip,
    this.enabled = true,
  });
  final List<DsMenuItem> items;
  final IconData icon;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final resolvedTooltip =
        tooltip ?? _materialLabels(context)?.showMenuTooltip ?? 'Open menu';
    final active = enabled && items.any((item) => item.onSelected != null);
    return _control(
      enabled: active,
      label: resolvedTooltip,
      button: true,
      child: DsTierScope.of(context).renderers.menu.build(
        context,
        DsMenuProps(
          items: active
              ? items
              : [
                  for (final item in items)
                    DsMenuItem(
                      label: item.label,
                      icon: item.icon,
                      shortcut: item.shortcut,
                      dividerBefore: item.dividerBefore,
                      destructive: item.destructive,
                    ),
                ],
          icon: icon,
          tooltip: resolvedTooltip,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsMenuProps {
  const DsMenuProps({
    required this.items,
    required this.icon,
    required this.tooltip,
    required this.enabled,
  });
  final List<DsMenuItem> items;
  final IconData icon;
  final String tooltip;
  final bool enabled;
}

abstract interface class DsMenuRenderer {
  Widget build(BuildContext context, DsMenuProps props);
}
