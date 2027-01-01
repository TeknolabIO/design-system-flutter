part of '../ds_contract.dart';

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
    return DsTierScope.of(context).renderers.label.build(
      context,
      DsLabelProps(
        text: text,
        requiredField: requiredField,
        disabled: disabled,
      ),
    );
  }
}

@immutable
class DsLabelProps {
  const DsLabelProps({
    required this.text,
    required this.requiredField,
    required this.disabled,
  });
  final String text;
  final bool requiredField;
  final bool disabled;
}

abstract interface class DsLabelRenderer {
  Widget build(BuildContext context, DsLabelProps props);
}

class DsBadge extends StatelessWidget {
  const DsBadge({
    super.key,
    required this.label,
    this.tone = DsTone.neutral,
    this.icon,
  });
  final String label;
  final DsTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.badge.build(
      context,
      DsBadgeProps(label: label, tone: tone, icon: icon),
    );
  }
}

@immutable
class DsBadgeProps {
  const DsBadgeProps({
    required this.label,
    required this.tone,
    required this.icon,
  });
  final String label;
  final DsTone tone;
  final IconData? icon;
}

abstract interface class DsBadgeRenderer {
  Widget build(BuildContext context, DsBadgeProps props);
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

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.avatar.build(
      context,
      DsAvatarProps(initials: initials, image: image, size: size, tone: tone),
    );
  }
}

@immutable
class DsAvatarProps {
  const DsAvatarProps({
    required this.initials,
    required this.image,
    required this.size,
    required this.tone,
  });
  final String? initials;
  final ImageProvider? image;
  final DsAvatarSize size;
  final DsTone tone;
}

abstract interface class DsAvatarRenderer {
  Widget build(BuildContext context, DsAvatarProps props);
}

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
    return DsTierScope.of(context).renderers.tooltip.build(
      context,
      DsTooltipProps(message: message, child: child, preferBelow: preferBelow),
    );
  }
}

@immutable
class DsTooltipProps {
  const DsTooltipProps({
    required this.message,
    required this.child,
    required this.preferBelow,
  });
  final String message;
  final Widget child;
  final bool preferBelow;
}

abstract interface class DsTooltipRenderer {
  Widget build(BuildContext context, DsTooltipProps props);
}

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
    return DsTierScope.of(context).renderers.divider.build(
      context,
      DsDividerProps(label: label, vertical: vertical, height: height),
    );
  }
}

@immutable
class DsDividerProps {
  const DsDividerProps({
    required this.label,
    required this.vertical,
    required this.height,
  });
  final String? label;
  final bool vertical;
  final double height;
}

abstract interface class DsDividerRenderer {
  Widget build(BuildContext context, DsDividerProps props);
}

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
    return DsTierScope.of(context).renderers.spinner.build(
      context,
      DsSpinnerProps(size: size, tone: tone, label: label),
    );
  }
}

@immutable
class DsSpinnerProps {
  const DsSpinnerProps({
    required this.size,
    required this.tone,
    required this.label,
  });
  final DsSpinnerSize size;
  final DsTone tone;
  final String? label;
}

abstract interface class DsSpinnerRenderer {
  Widget build(BuildContext context, DsSpinnerProps props);
}

class DsProgressBar extends StatelessWidget {
  const DsProgressBar({
    super.key,
    this.value,
    this.tone = DsTone.primary,
    this.label,
  });
  final double? value;
  final DsTone tone;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.progressBar.build(
      context,
      DsProgressBarProps(value: value, tone: tone, label: label),
    );
  }
}

@immutable
class DsProgressBarProps {
  const DsProgressBarProps({
    required this.value,
    required this.tone,
    required this.label,
  });
  final double? value;
  final DsTone tone;
  final String? label;
}

abstract interface class DsProgressBarRenderer {
  Widget build(BuildContext context, DsProgressBarProps props);
}

class DsCard extends StatelessWidget {
  const DsCard({super.key, required this.child, this.padding, this.onTap});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.card.build(
      context,
      DsCardProps(child: child, padding: padding, onTap: onTap),
    );
  }
}

@immutable
class DsCardProps {
  const DsCardProps({
    required this.child,
    required this.padding,
    required this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
}

abstract interface class DsCardRenderer {
  Widget build(BuildContext context, DsCardProps props);
}

class DsAlert extends StatelessWidget {
  const DsAlert({
    super.key,
    required this.title,
    this.description,
    this.tone = DsTone.info,
    this.icon,
    this.action,
    this.onDismiss,
    this.dismissTooltip,
  });
  final String title;
  final String? description;
  final DsTone tone;
  final IconData? icon;
  final Widget? action;
  final VoidCallback? onDismiss;
  final String? dismissTooltip;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.alert.build(
      context,
      DsAlertProps(
        title: title,
        description: description,
        tone: tone,
        icon: icon,
        action: action,
        onDismiss: onDismiss,
        dismissTooltip:
            dismissTooltip ??
            _materialLabels(context)?.modalBarrierDismissLabel ??
            'Dismiss',
      ),
    );
  }
}

@immutable
class DsAlertProps {
  const DsAlertProps({
    required this.title,
    required this.description,
    required this.tone,
    required this.icon,
    required this.action,
    required this.onDismiss,
    required this.dismissTooltip,
  });
  final String title;
  final String? description;
  final DsTone tone;
  final IconData? icon;
  final Widget? action;
  final VoidCallback? onDismiss;
  final String dismissTooltip;
}

abstract interface class DsAlertRenderer {
  Widget build(BuildContext context, DsAlertProps props);
}
