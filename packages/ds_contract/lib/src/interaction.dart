part of '../ds_contract.dart';

/// Let native controls handle keys first. Fall back when the focused renderer
/// doesn't bind the contract keys. Never add a second traversal stop.
Widget _control({
  required Widget child,
  required bool enabled,
  bool interactive = true,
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
  final semantics = Semantics(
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
  if (enabled &&
      interactive &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    return _TouchTarget(child: semantics);
  }
  return semantics;
}

class _TouchTarget extends SingleChildRenderObjectWidget {
  const _TouchTarget({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderTouchTarget();
}

class _RenderTouchTarget extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    if (size.isEmpty) return false;

    // Ancestors determine the available space. Redirect only the extra
    // margin to the renderer, preserving the coordinate along long controls.
    final center = size.center(Offset.zero);
    final bounds = Rect.fromCenter(
      center: center,
      width: size.width < 48 ? 48 : size.width,
      height: size.height < 48 ? 48 : size.height,
    );
    if (!bounds.contains(position)) return false;
    // A parent can visit us before the control under the pointer. Probe
    // only within sibling bounds so adjacent margins don't test each other.
    final container = parent;
    if (container is RenderBox) {
      final point = localToGlobal(position, ancestor: container);
      var overSibling = false;
      container.visitChildren((sibling) {
        if (overSibling ||
            sibling == this ||
            sibling is! RenderBox ||
            !sibling.hasSize) {
          return;
        }
        final local = sibling.globalToLocal(point, ancestor: container);
        if (!sibling.size.contains(local)) return;
        final probe = BoxHitTestResult();
        if (!sibling.hitTest(probe, position: local)) return;

        // Painted backgrounds can report a hit without handling input.
        // Respect gesture listeners and controls, including disabled ones
        // whose AbsorbPointer hides the renderer's listener.
        overSibling = probe.path.any((entry) {
          final target = entry.target;
          return target is RenderPointerListener ||
              target is _RenderTouchTarget ||
              (target is RenderSemanticsAnnotations &&
                  target.properties.enabled != null);
        });
      });
      if (overSibling) return false;
    }

    final target = Offset(
      position.dx < 0 || position.dx >= size.width ? center.dx : position.dx,
      position.dy < 0 || position.dy >= size.height ? center.dy : position.dy,
    );
    return result.addWithPaintOffset(
      offset: position - target,
      position: position,
      hitTest: (result, local) => super.hitTest(result, position: local),
    );
  }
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
