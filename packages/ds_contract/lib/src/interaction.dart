part of '../ds_contract.dart';

/// Let native controls handle keys first. Fall back when the focused renderer
/// doesn't bind the contract keys. Never add a second traversal stop.
Widget _control({
  required Widget child,
  required bool enabled,
  String? label,
  String? hint,
  String? disabledValue,
  bool? button,
  bool? checked,
  bool? toggled,
  bool? selected,
  bool? readOnly,
  bool? mixed,
  bool? expanded,
  bool loading = false,
  VoidCallback? activate,
  VoidCallback? previous,
  VoidCallback? next,
}) {
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    child = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: child,
    );
  }
  if (!enabled) {
    child = ExcludeFocus(child: AbsorbPointer(child: child));
  } else if (activate != null || next != null) {
    child = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final rtl = Directionality.maybeOf(node.context!) == TextDirection.rtl;
        final action = switch (event.logicalKey) {
          LogicalKeyboardKey.enter || LogicalKeyboardKey.space => activate,
          LogicalKeyboardKey.arrowLeft => rtl ? next : previous,
          LogicalKeyboardKey.arrowRight => rtl ? previous : next,
          LogicalKeyboardKey.arrowUp => previous,
          LogicalKeyboardKey.arrowDown => next,
          _ => null,
        };
        if (action == null) return KeyEventResult.ignored;
        action();
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
  return Semantics(
    enabled: enabled,
    button: button,
    checked: checked,
    mixed: mixed,
    toggled: toggled,
    selected: selected,
    expanded: expanded,
    readOnly: readOnly,
    textField: readOnly == null ? null : true,
    hint: hint,
    liveRegion: loading,
    value: loading ? 'Busy' : (enabled ? null : disabledValue),
    // Disabled descendants must not expose their own semantic actions.
    excludeSemantics: !enabled,
    label: enabled ? null : label,
    child: child,
  );
}

VoidCallback? _move<T>(
  List<T> values,
  T? current,
  ValueChanged<T>? change,
  int step,
) {
  if (change == null || values.isEmpty) return null;
  return () {
    final index = values.indexWhere((value) => value == current);
    final start = index < 0 && step < 0 ? 0 : index;
    change(values[(start + step) % values.length]);
  };
}
