import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'atoms.dart';
import 'locale.dart';
import 'look.dart';
import 'organisms.dart';


/// Tooltips and accessibility names of [DsSideNavPanel] controls.
///
/// A null field keeps the built-in English text, except [showMenuTooltip],
/// which uses [MaterialLocalizations.showMenuTooltip] when that localization
/// is available.
class DsSideNavLabels {
  const DsSideNavLabels({
    this.expandMenuTooltip,
    this.collapseMenuTooltip,
    this.hideMenuTooltip,
    this.showMenuTooltip,
    this.resizeNavigationLabel,
  });

  /// Tooltip of the style toggle while the menu is a rail. Default: `Expand menu`.
  final String? expandMenuTooltip;

  /// Tooltip of the style toggle while the menu is expanded.
  /// Default: `Collapse menu to rail`.
  final String? collapseMenuTooltip;

  /// Tooltip of the hide button. Default: `Hide menu`.
  final String? hideMenuTooltip;

  /// Tooltip of the restore button on the hidden strip.
  final String? showMenuTooltip;

  /// Semantics label of the resize divider. Default: `Resize navigation`.
  final String? resizeNavigationLabel;
}

/// How the side menu chooses between its two visual styles.
///
/// See [DsSideNavPanel] for how the toggle button and drag resizing interact
/// with this mode.
enum DsSideNavStyleMode {
  /// The style follows the menu column width: [DsSideNavStyle.rail] below
  /// [DsSideNavPanel.expandThreshold], [DsSideNavStyle.expanded] at or above it.
  auto,

  /// Pin the expanded style (small icon, label on the right).
  expanded,

  /// Pin the rail style (large icon, label underneath).
  rail,
}

/// Visual style of the side menu.
enum DsSideNavStyle {
  /// Small icon with the label on the right, inline expandable submenus.
  expanded,

  /// Large icon with the label underneath (compact rail).
  rail,
}

/// Side menu column with drag resizing, style switching, hide/restore and a
/// content area beside it.
///
/// The column hosts a [DsSideNav]. Its width can be dragged with the divider
/// between the menu and [child]; the minimum width is [railWidth], the width
/// of the large-icon rail. The style is resolved from [styleMode] (or the
/// initial [DsSideNavStyleMode.auto]) and the current width:
///
/// * `auto`: rail below [expandThreshold], expanded at or above it.
/// * `expanded` / `rail`: pinned by the toggle button.
/// * Dragging the divider always returns to `auto`, so widening past the
///   threshold switches to the expanded style and narrowing switches to rail.
/// * The toggle button pins the opposite of the currently rendered style and
///   resizes the column to [railWidth] or to the last expanded width.
/// * Hiding collapses the column to a thin [hiddenStripWidth] strip with a
///   single restore button. Restoring brings back the previous width and mode.
class DsSideNavPanel extends StatefulWidget {
  const DsSideNavPanel({
    super.key,
    required this.items,
    required this.selectedId,
    required this.child,
    this.onSelected,
    this.tone = DsSideNavTone.surface,
    this.header,
    this.navFooter,
    this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout,
    this.styleMode,
    this.initialStyleMode = DsSideNavStyleMode.auto,
    this.onStyleModeChanged,
    this.width,
    this.initialWidth = 272,
    this.onWidthChanged,
    this.hidden,
    this.initiallyHidden = false,
    this.onHiddenChanged,
    this.resizable = true,
    this.hideable = true,
    this.showControls = true,
    this.railWidth = 88,
    this.expandThreshold = 168,
    this.maxWidth = 420,
    this.hiddenStripWidth = 28,
    this.expandedIds,
    this.onExpandedChanged,
    this.labels = const DsSideNavLabels(),
  });

  final List<DsNavItem> items;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final Widget child;
  final DsSideNavTone tone;
  final Widget? header;
  final Widget? navFooter;
  final DsRailSubmenuBehavior railSubmenuBehavior;

  /// Controlled style mode. When null the panel manages it internally.
  final DsSideNavStyleMode? styleMode;
  final DsSideNavStyleMode initialStyleMode;
  final ValueChanged<DsSideNavStyleMode>? onStyleModeChanged;

  /// Controlled column width. When null the panel manages it internally.
  final double? width;
  final double initialWidth;
  final ValueChanged<double>? onWidthChanged;

  /// Controlled hidden state. When null the panel manages it internally.
  final bool? hidden;
  final bool initiallyHidden;
  final ValueChanged<bool>? onHiddenChanged;

  final bool resizable;
  final bool hideable;

  /// Shows the style toggle and hide buttons in the menu footer.
  final bool showControls;

  /// Width of the large-icon rail and minimum drag width.
  final double railWidth;

  /// In auto mode, widths below this value render the rail style.
  final double expandThreshold;
  final double maxWidth;
  final double hiddenStripWidth;
  final Set<String>? expandedIds;
  final ValueChanged<Set<String>>? onExpandedChanged;

  /// Tooltips and the resize label of the panel controls.
  final DsSideNavLabels labels;

  @override
  State<DsSideNavPanel> createState() => _DsSideNavPanelState();
}

class _DsSideNavPanelState extends State<DsSideNavPanel> {
  late double _width;
  late double _lastExpandedWidth;
  late DsSideNavStyleMode _mode;
  late bool _hidden;
  late Set<String> _expanded;
  bool _expansionControlled = false;
  bool _dragging = false;
  bool _dividerFocused = false;

  @override
  void initState() {
    super.initState();
    _width = (widget.width ?? widget.initialWidth).clamp(widget.railWidth, widget.maxWidth);
    _lastExpandedWidth = _width >= widget.expandThreshold ? _width : 272.0.clamp(widget.expandThreshold, widget.maxWidth);
    _mode = widget.styleMode ?? widget.initialStyleMode;
    _hidden = widget.hidden ?? widget.initiallyHidden;
    _expanded = {...?widget.expandedIds};
    _expansionControlled = widget.expandedIds != null;
  }

  @override
  void didUpdateWidget(covariant DsSideNavPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.width != null && widget.width != oldWidget.width) {
      _width = widget.width!.clamp(widget.railWidth, widget.maxWidth);
    }
    if (widget.styleMode != null) _mode = widget.styleMode!;
    if (widget.hidden != null) _hidden = widget.hidden!;
    if (widget.expandedIds != null) {
      _expanded = {...widget.expandedIds!};
      _expansionControlled = true;
    }
  }

  double get _currentWidth => widget.width ?? _width;
  DsSideNavStyleMode get _currentMode => widget.styleMode ?? _mode;
  bool get _currentHidden => widget.hidden ?? _hidden;

  DsSideNavStyle get _style {
    switch (_currentMode) {
      case DsSideNavStyleMode.expanded:
        return DsSideNavStyle.expanded;
      case DsSideNavStyleMode.rail:
        return DsSideNavStyle.rail;
      case DsSideNavStyleMode.auto:
        return _currentWidth < widget.expandThreshold ? DsSideNavStyle.rail : DsSideNavStyle.expanded;
    }
  }

  void _setWidth(double value, {bool fromDrag = false}) {
    final next = value.clamp(widget.railWidth, widget.maxWidth).toDouble();
    final previousMode = _currentMode;
    setState(() {
      if (widget.width == null) _width = next;
      if (next >= widget.expandThreshold) _lastExpandedWidth = next;
      if (fromDrag && widget.styleMode == null) _mode = DsSideNavStyleMode.auto;
    });
    widget.onWidthChanged?.call(next);
    if (fromDrag && previousMode != DsSideNavStyleMode.auto && widget.styleMode == null) {
      widget.onStyleModeChanged?.call(DsSideNavStyleMode.auto);
    }
  }

  void _setMode(DsSideNavStyleMode mode) {
    if (widget.styleMode == null) setState(() => _mode = mode);
    widget.onStyleModeChanged?.call(mode);
  }

  void _toggleStyle() {
    if (_style == DsSideNavStyle.expanded) {
      _setMode(DsSideNavStyleMode.rail);
      _setWidth(widget.railWidth);
    } else {
      _setMode(DsSideNavStyleMode.expanded);
      final target = _lastExpandedWidth >= widget.expandThreshold ? _lastExpandedWidth : 272.0;
      _setWidth(target.clamp(widget.expandThreshold, widget.maxWidth).toDouble());
    }
  }

  void _setHidden(bool value) {
    if (widget.hidden == null) setState(() => _hidden = value);
    widget.onHiddenChanged?.call(value);
  }

  void _expandFromRail(String groupId) {
    // DsSideNav expands the group itself and reports it through
    // onExpandedChanged; the panel only switches to the expanded style.
    _setMode(DsSideNavStyleMode.expanded);
    final target = _lastExpandedWidth >= widget.expandThreshold ? _lastExpandedWidth : 272.0;
    _setWidth(target.clamp(widget.expandThreshold, widget.maxWidth).toDouble());
  }

  KeyEventResult _dividerKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    const step = 16.0;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _setWidth(_currentWidth - step, fromDrag: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _setWidth(_currentWidth + step, fromDrag: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _setWidth(widget.railWidth, fromDrag: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _setWidth(widget.maxWidth, fromDrag: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final hidden = _currentHidden;
    final columnWidth = hidden ? widget.hiddenStripWidth : _currentWidth;

    Widget buildColumn(bool rail) {
      final controls = widget.showControls
          ? _SideNavPanelControls(
              rail: rail,
              hideable: widget.hideable,
              labels: widget.labels,
              onToggleStyle: _toggleStyle,
              onHide: () => _setHidden(true),
            )
          : null;
      final footer = widget.navFooter == null && controls == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?widget.navFooter,
                if (widget.navFooter != null && controls != null) const SizedBox(height: 6),
                ?controls,
              ],
            );
      return DsSideNav(
        items: widget.items,
        selectedId: widget.selectedId,
        onSelected: widget.onSelected,
        collapsed: rail,
        tone: widget.tone,
        header: rail ? null : widget.header,
        footer: footer,
        width: _currentWidth,
        railWidth: _currentWidth,
        fillWidth: true,
        railSubmenuBehavior: widget.railSubmenuBehavior,
        onRailExpandRequested: _expandFromRail,
        expandedIds: _expansionControlled ? _expanded : null,
        onExpandedChanged: (ids) {
          if (widget.expandedIds == null) {
            setState(() {
              _expansionControlled = true;
              _expanded = {...ids};
            });
          }
          widget.onExpandedChanged?.call(ids);
        },
      );
    }

    final column = hidden
        ? _HiddenStrip(
            width: widget.hiddenStripWidth,
            labels: widget.labels,
            onRestore: () => _setHidden(false),
          )
        : LayoutBuilder(
            builder: (context, constraints) {
              // Follow the animated width so the expanded layout never renders
              // in a column narrower than the threshold.
              final rail = _style == DsSideNavStyle.rail ||
                  constraints.maxWidth < widget.expandThreshold - 0.5;
              return buildColumn(rail);
            },
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: _dragging ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: columnWidth,
          child: column,
        ),
        if (!hidden && widget.resizable)
          _ResizeDivider(
            labels: widget.labels,
            focused: _dividerFocused,
            width: _currentWidth,
            minWidth: widget.railWidth,
            maxWidth: widget.maxWidth,
            onFocusChange: (value) => setState(() => _dividerFocused = value),
            onKey: _dividerKey,
            onDragStart: () => setState(() => _dragging = true),
            onDragUpdate: (dx) => _setWidth(_currentWidth + dx, fromDrag: true),
            onDragEnd: () => setState(() => _dragging = false),
            borderColor: paint.colors.border,
            focusColor: paint.colors.focus,
          )
        else
          const SizedBox.shrink(),
        Expanded(child: widget.child),
      ],
    );
  }
}

class _SideNavPanelControls extends StatelessWidget {
  const _SideNavPanelControls({
    required this.rail,
    required this.hideable,
    required this.onToggleStyle,
    required this.onHide,
    required this.labels,
  });

  final bool rail;
  final bool hideable;
  final DsSideNavLabels labels;
  final VoidCallback onToggleStyle;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final toggle = DsTooltip(
      message: rail
          ? (labels.expandMenuTooltip ?? 'Expand menu')
          : (labels.collapseMenuTooltip ?? 'Collapse menu to rail'),
      child: DsIconButton(
        key: const ValueKey('ds-side-nav-style-toggle'),
        icon: rail ? Icons.keyboard_double_arrow_right : Icons.keyboard_double_arrow_left,
        onPressed: onToggleStyle,
      ),
    );
    final hide = hideable
        ? DsTooltip(
            message: labels.hideMenuTooltip ?? 'Hide menu',
            child: DsIconButton(
              key: const ValueKey('ds-side-nav-hide'),
              icon: Icons.view_sidebar_outlined,
              variant: DsIconButtonVariant.outline,
              onPressed: onHide,
            ),
          )
        : null;
    final dividerColor = paint.colors.border;
    if (rail) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          toggle,
          if (hide != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Container(width: 28, height: 1, color: dividerColor),
            ),
            hide,
          ],
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        toggle,
        if (hide != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(width: 1, height: 20, color: dividerColor),
          ),
          hide,
        ],
      ],
    );
  }
}

class _HiddenStrip extends StatelessWidget {
  const _HiddenStrip({
    required this.width,
    required this.onRestore,
    required this.labels,
  });

  final double width;
  final DsSideNavLabels labels;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      key: const ValueKey('ds-side-nav-hidden-strip'),
      width: width,
      decoration: BoxDecoration(
        color: paint.colors.surface,
        border: Border(right: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.only(top: 14),
      child: DsTooltip(
        message: labels.showMenuTooltip ??
            dsMaterialLocalizations(context)?.showMenuTooltip ??
            'Show menu',
        child: IconButton(
        key: const ValueKey('ds-side-nav-restore'),
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: width - 4, height: 32),
        iconSize: 18,
        icon: Icon(Icons.view_sidebar_outlined, color: paint.colors.muted),
        onPressed: onRestore,
        ),
      ),
    );
  }
}

class _ResizeDivider extends StatelessWidget {
  const _ResizeDivider({
    required this.labels,
    required this.focused,
    required this.width,
    required this.minWidth,
    required this.maxWidth,
    required this.onFocusChange,
    required this.onKey,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.borderColor,
    required this.focusColor,
  });

  final DsSideNavLabels labels;
  final bool focused;
  final double width;
  final double minWidth;
  final double maxWidth;
  final ValueChanged<bool> onFocusChange;
  final KeyEventResult Function(FocusNode, KeyEvent) onKey;
  final VoidCallback onDragStart;
  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDragEnd;
  final Color borderColor;
  final Color focusColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      slider: true,
      label: labels.resizeNavigationLabel ?? 'Resize navigation',
      value: width.round().toString(),
      child: Focus(
        onFocusChange: onFocusChange,
        onKeyEvent: onKey,
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          child: GestureDetector(
            key: const ValueKey('ds-side-nav-resize-divider'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => onDragStart(),
            onHorizontalDragUpdate: (details) => onDragUpdate(details.delta.dx),
            onHorizontalDragEnd: (_) => onDragEnd(),
            onHorizontalDragCancel: onDragEnd,
            child: Container(
              width: 8,
              color: Colors.transparent,
              alignment: Alignment.center,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: focused ? 3 : 1,
                color: focused ? focusColor : borderColor.withValues(alpha: 0.0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
