part of '../ds_contract.dart';

void showDsToast(
  BuildContext context, {
  required String message,
  DsTone tone = DsTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
}) => DsTierScope.of(context).renderers.toast.show(
  context,
  DsToastProps(
    message: message,
    tone: tone,
    actionLabel: actionLabel,
    onAction: onAction,
  ),
);

@immutable
class DsToastProps {
  const DsToastProps({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
  });
  final String message;
  final DsTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
}

abstract interface class DsToastRenderer {
  void show(BuildContext context, DsToastProps props);
}

Future<T?> showDsModal<T>(
  BuildContext context, {
  required Widget child,
  String? title,
  DsModalPlacement placement = DsModalPlacement.dialog,
}) => DsTierScope.of(context).renderers.modal.show<T>(
  context,
  DsModalProps(child: child, title: title, placement: placement),
);

@immutable
class DsModalProps {
  const DsModalProps({
    required this.child,
    required this.title,
    required this.placement,
  });
  final Widget child;
  final String? title;
  final DsModalPlacement placement;
}

abstract interface class DsModalRenderer {
  Future<T?> show<T>(BuildContext context, DsModalProps props);
}

Future<bool?> showDsConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) => DsTierScope.of(context).renderers.confirmDialog.show(
  context,
  DsConfirmDialogProps(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    destructive: destructive,
  ),
);

@immutable
class DsConfirmDialogProps {
  const DsConfirmDialogProps({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });
  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
}

abstract interface class DsConfirmDialogRenderer {
  Future<bool?> show(BuildContext context, DsConfirmDialogProps props);
}
