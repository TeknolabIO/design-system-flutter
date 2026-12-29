import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'atoms.dart';
import 'look.dart';
import 'locale.dart';
import 'molecules.dart';

enum DsModalPlacement { dialog, sheet }

Future<T?> showDsModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  DsModalPlacement placement = DsModalPlacement.dialog,
  String? title,
}) {
  final paint = DsPaint.of(context);
  Widget frame(BuildContext context, Widget child) {
    return DsCatalogScope(
      look: paint.look,
      contrast: paint.colors.contrast,
      child: Material(
        color: paint.colors.surface,
        child: Padding(
          padding: EdgeInsets.all(paint.brand.spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Text(title, style: TextStyle(color: paint.colors.ink, fontSize: 18, fontWeight: FontWeight.w700)),
                SizedBox(height: paint.brand.spacing.md),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }

  if (placement == DsModalPlacement.sheet) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: paint.colors.surface,
      showDragHandle: true,
      builder: (context) => frame(context, builder(context)),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: paint.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: paint.shape,
        side: BorderSide(color: paint.colors.border, width: paint.borderWidth),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: frame(context, builder(context)),
      ),
    ),
  );
}

class DsModal extends StatelessWidget {
  const DsModal({
    super.key,
    required this.child,
    this.title,
  });

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsSurfaceCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700, fontSize: 18)),
            SizedBox(height: paint.brand.spacing.sm),
          ],
          child,
        ],
      ),
    );
  }
}

Future<bool?> showDsConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) {
  return showDsModal<bool>(
    context,
    title: title,
    builder: (context) {
      final paint = DsPaint.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) Text(message, style: TextStyle(color: paint.colors.muted)),
          SizedBox(height: paint.brand.spacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              DsCatalogButton(
                label: cancelLabel,
                variant: DsCatalogButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(false),
              ),
              SizedBox(width: paint.brand.spacing.sm),
              DsCatalogButton(
                label: confirmLabel,
                variant: destructive ? DsCatalogButtonVariant.destructive : DsCatalogButtonVariant.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ],
      );
    },
  );
}

@immutable
class DsMenuItem {
  const DsMenuItem({
    required this.label,
    this.icon,
    this.shortcut,
    this.onSelected,
    this.dividerBefore = false,
    this.destructive = false,
  });

  final String label;
  final IconData? icon;
  final String? shortcut;
  final VoidCallback? onSelected;
  final bool dividerBefore;
  final bool destructive;
}

class DsMenu extends StatelessWidget {
  const DsMenu({
    super.key,
    required this.items,
    this.icon = Icons.more_horiz,
    this.tooltip,
  });

  final List<DsMenuItem> items;
  final IconData icon;
  /// Tooltip of the menu button. Defaults to
  /// [MaterialLocalizations.showMenuTooltip], or `Open menu`.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final resolvedTooltip = tooltip ??
        dsMaterialLocalizations(context)?.showMenuTooltip ??
        'Open menu';
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(paint.colors.surface),
        side: WidgetStatePropertyAll(BorderSide(color: paint.colors.border, width: paint.borderWidth)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: paint.shape)),
      ),
      menuChildren: [
        for (final item in items) ...[
          if (item.dividerBefore) const Divider(height: 8),
          MenuItemButton(
            onPressed: item.onSelected,
            leadingIcon: item.icon == null
                ? null
                : Icon(item.icon, size: 18, color: item.destructive ? paint.colors.danger : paint.colors.ink),
            trailingIcon: item.shortcut == null
                ? null
                : Text(item.shortcut!, style: TextStyle(color: paint.colors.muted, fontSize: 12)),
            child: Text(
              item.label,
              style: TextStyle(color: item.destructive ? paint.colors.danger : paint.colors.ink),
            ),
          ),
        ],
      ],
      builder: (context, controller, child) {
        return DsIconButton(
          icon: icon,
          tooltip: resolvedTooltip,
          variant: DsIconButtonVariant.outline,
          onPressed: () => controller.isOpen ? controller.close() : controller.open(),
        );
      },
    );
  }
}

@immutable
class DsTableColumn {
  const DsTableColumn({required this.label, this.sortable = true});

  final String label;
  final bool sortable;
}

enum DsTableStatus { ready, loading, empty }


/// Data table with optional sorting, loading and empty states, and pagination.
class DsCatalogTable extends StatelessWidget {
  const DsCatalogTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.status = DsTableStatus.ready,
    this.emptyLabel = 'No rows',
    this.loadingLabel = 'Loading rows',
    this.page,
    this.pageCount,
    this.totalCount,
    this.onPageChanged,
  });

  final List<DsTableColumn> columns;
  final List<List<Widget>> rows;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int columnIndex, bool ascending)? onSort;
  final DsTableStatus status;
  final String emptyLabel;

  /// Loading label. Defaults to `Loading rows`.
  final String loadingLabel;
  final int? page;
  final int? pageCount;
  final int? totalCount;
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    Widget body;
    if (status == DsTableStatus.loading) {
      body = Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: DsSpinner(label: loadingLabel)),
      );
    } else if (status == DsTableStatus.empty || rows.isEmpty) {
      body = Padding(
        padding: EdgeInsets.all(paint.brand.spacing.lg),
        child: Center(
          child: Text(emptyLabel, style: TextStyle(color: paint.colors.muted)),
        ),
      );
    } else {
      body = LayoutBuilder(
        builder: (context, constraints) {
          final table = DataTable(
            sortColumnIndex: sortColumnIndex,
            sortAscending: sortAscending,
            headingRowHeight: 46,
            dataRowMinHeight: 50,
            dataRowMaxHeight: 56,
            horizontalMargin: paint.brand.spacing.md,
            columnSpacing: paint.brand.spacing.lg,
            dividerThickness: paint.borderWidth,
            headingRowColor: WidgetStatePropertyAll(
              paint.colors.canvas.withValues(alpha: paint.colors.isDark ? 0.55 : 0.7),
            ),
            headingTextStyle: TextStyle(
              color: paint.colors.muted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.3,
            ),
            dataTextStyle: TextStyle(
              color: paint.colors.ink,
              fontSize: 13.5,
            ),
            columns: [
              for (var i = 0; i < columns.length; i++)
                DataColumn(
                  label: Text(columns[i].label),
                  onSort: columns[i].sortable && onSort != null
                      ? (index, ascending) => onSort!(index, ascending)
                      : null,
                ),
            ],
            rows: [
              for (final row in rows)
                DataRow(cells: [for (final cell in row) DataCell(cell)]),
            ],
          );
          if (!constraints.hasBoundedWidth) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: table,
            );
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: table,
            ),
          );
        },
      );
    }

    return DsSurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: paint.shape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            if (page != null && pageCount != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: paint.brand.spacing.md,
                  vertical: paint.brand.spacing.sm + 2,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: paint.colors.border, width: paint.borderWidth),
                  ),
                ),
                child: DsPagination(
                  page: page!,
                  pageCount: pageCount!,
                  totalCount: totalCount,
                  onPageChanged: onPageChanged,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum DsDateTimeMode { date, time, range }

@immutable
class DsDateTimeRange {
  const DsDateTimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

/// Inline calendar for a single date, a date range, or a time.
class DsDateTimePicker extends StatefulWidget {
  const DsDateTimePicker({
    super.key,
    this.mode = DsDateTimeMode.date,
    this.initialDate,
    this.initialRange,
    this.initialTime,
    this.onDateChanged,
    this.onRangeChanged,
    this.onTimeChanged,
    this.enabled = true,
    this.locale,
    this.previousMonthTooltip,
    this.nextMonthTooltip,
    this.selectTimeLabel,
    this.selectedLabelBuilder,
    this.rangeStartLabelBuilder,
  });

  final DsDateTimeMode mode;
  final DateTime? initialDate;
  final DsDateTimeRange? initialRange;
  final TimeOfDay? initialTime;
  final ValueChanged<DateTime>? onDateChanged;
  final ValueChanged<DsDateTimeRange>? onRangeChanged;
  final ValueChanged<TimeOfDay>? onTimeChanged;

  /// When false, the picker is muted and ignores day, month and time changes.
  final bool enabled;

  /// Locale for month names, weekday names, the first day of the week, and the
  /// displayed date and time.
  ///
  /// When null, the picker uses [DsLocaleScope], then the app locale, then the
  /// platform locale, then `en_US`.
  final Locale? locale;

  /// Tooltip of the previous-month button. Defaults to
  /// [MaterialLocalizations.previousMonthTooltip].
  final String? previousMonthTooltip;

  /// Tooltip of the next-month button. Defaults to
  /// [MaterialLocalizations.nextMonthTooltip].
  final String? nextMonthTooltip;

  /// Heading of the time picker. Defaults to
  /// [MaterialLocalizations.timePickerDialHelpText].
  final String? selectTimeLabel;

  /// Builds the summary under a selected date. Receives the locale-formatted
  /// date. Defaults to `Selected: <date>`.
  final String Function(String formattedDate)? selectedLabelBuilder;

  /// Builds the summary after the first day of a range is picked. Receives the
  /// locale-formatted start date. Defaults to `From <date> (pick end)`.
  final String Function(String formattedDate)? rangeStartLabelBuilder;

  @override
  State<DsDateTimePicker> createState() => _DsDateTimePickerState();
}

class _DsDateTimePickerState extends State<DsDateTimePicker> {
  late DateTime _month;
  DateTime? _selected;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _rangeStart = widget.initialRange?.start;
    _rangeEnd = widget.initialRange?.end;
    _time = widget.initialTime ?? const TimeOfDay(hour: 9, minute: 0);
    final anchor = _selected ?? _rangeStart ?? DateTime.now();
    _month = DateTime(anchor.year, anchor.month);
  }

  void _pick(DateTime day) {
    if (widget.mode == DsDateTimeMode.range) {
      setState(() {
        if (_rangeStart == null || _rangeEnd != null) {
          _rangeStart = day;
          _rangeEnd = null;
        } else if (day.isBefore(_rangeStart!)) {
          _rangeEnd = _rangeStart;
          _rangeStart = day;
        } else {
          _rangeEnd = day;
        }
      });
      if (_rangeStart != null && _rangeEnd != null) {
        widget.onRangeChanged?.call(DsDateTimeRange(start: _rangeStart!, end: _rangeEnd!));
      }
      return;
    }
    setState(() => _selected = day);
    widget.onDateChanged?.call(day);
  }

  bool _isRangeEdge(DateTime day) {
    if (_rangeStart != null && _sameDay(day, _rangeStart!)) return true;
    if (_rangeEnd != null && _sameDay(day, _rangeEnd!)) return true;
    return false;
  }

  bool _isRangeMiddle(DateTime day) {
    if (_rangeStart == null || _rangeEnd == null) return false;
    return day.isAfter(_rangeStart!) && day.isBefore(_rangeEnd!);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;


  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return IgnorePointer(
        child: Opacity(opacity: 0.55, child: _buildPicker(context)),
      );
    }
    return _buildPicker(context);
  }

  Widget _buildPicker(BuildContext context) {
    final paint = DsPaint.of(context);
    final calendar = DsCalendarLocale.of(context, widget.locale);
    final material = dsMaterialLocalizations(context);
    if (widget.mode == DsDateTimeMode.time) {
      return DsSurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule_outlined, size: 16, color: paint.colors.muted),
                const SizedBox(width: 6),
                Text(
                  widget.selectTimeLabel ??
                      material?.timePickerDialHelpText ??
                      'Select Time',
                  style: TextStyle(
                    color: paint.colors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: paint.soft(DsTone.primary),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    calendar.time(_time),
                    style: TextStyle(
                      color: paint.colors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: paint.brand.spacing.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DsQuantityStepper(
                  value: _time.hour,
                  min: 0,
                  max: 23,
                  onChanged: (value) {
                    setState(() => _time = TimeOfDay(hour: value, minute: _time.minute));
                    widget.onTimeChanged?.call(_time);
                  },
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm),
                  child: Text(
                    ':',
                    style: TextStyle(
                      color: paint.colors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                DsQuantityStepper(
                  value: _time.minute,
                  min: 0,
                  max: 59,
                  step: 5,
                  onChanged: (value) {
                    setState(() => _time = TimeOfDay(hour: _time.hour, minute: value));
                    widget.onTimeChanged?.call(_time);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = calendar.leadingBlanks(
      DateTime(_month.year, _month.month, 1).weekday,
    );
    final cells = leading + daysInMonth;
    final monthLabel = calendar.monthYear(_month);
    final weekdayLabels = calendar.weekdayLabels;

    String? summary;
    if (widget.mode == DsDateTimeMode.range) {
      if (_rangeStart != null && _rangeEnd != null) {
        summary =
            '${calendar.mediumDate(_rangeStart!)} – ${calendar.mediumDate(_rangeEnd!)}';
      } else if (_rangeStart != null) {
        final start = calendar.mediumDate(_rangeStart!);
        summary = widget.rangeStartLabelBuilder?.call(start) ??
            'From $start (pick end)';
      }
    } else if (_selected != null) {
      final selected = calendar.mediumDate(_selected!);
      summary = widget.selectedLabelBuilder?.call(selected) ??
          'Selected: $selected';
    }

    return DsSurfaceCard(
      child: SizedBox(
        width: 312,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                DsIconButton(
                  icon: Icons.chevron_left,
                  tooltip: widget.previousMonthTooltip ??
                      material?.previousMonthTooltip ??
                      'Previous month',
                  variant: DsIconButtonVariant.outline,
                  size: 32,
                  iconSize: 18,
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Expanded(
                  child: Text(
                    monthLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: paint.colors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                DsIconButton(
                  icon: Icons.chevron_right,
                  tooltip: widget.nextMonthTooltip ??
                      material?.nextMonthTooltip ??
                      'Next month',
                  variant: DsIconButtonVariant.outline,
                  size: 32,
                  iconSize: 18,
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ],
            ),
            SizedBox(height: paint.brand.spacing.md),
            Row(
              children: [
                for (final label in weekdayLabels)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: paint.colors.muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: paint.brand.spacing.xs),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemBuilder: (context, index) {
                if (index < leading) return const SizedBox.shrink();
                final day = DateTime(_month.year, _month.month, index - leading + 1);
                final isToday = _sameDay(day, today);
                final isSelected = widget.mode == DsDateTimeMode.range
                    ? _isRangeEdge(day)
                    : _selected != null && _sameDay(day, _selected!);
                final inMidRange = widget.mode == DsDateTimeMode.range && _isRangeMiddle(day);

                final bg = isSelected
                    ? paint.colors.primary
                    : inMidRange
                        ? paint.colors.primary.withValues(alpha: 0.16)
                        : Colors.transparent;
                final textColor = isSelected
                    ? paint.colors.onPrimary
                    : isToday
                        ? paint.colors.primary
                        : paint.colors.ink;

                return InkWell(
                  onTap: () => _pick(day),
                  customBorder: const CircleBorder(),
                  child: Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      border: isToday && !isSelected
                          ? Border.all(
                              color: paint.colors.primary.withValues(alpha: 0.7),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
            if (summary != null) ...[
              SizedBox(height: paint.brand.spacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: paint.colors.canvas.withValues(alpha: 0.65),
                  borderRadius: paint.controlShape,
                  border: Border.all(color: paint.colors.border, width: paint.borderWidth),
                ),
                child: Text(
                  summary,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: paint.colors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

@immutable
/// A side navigation entry. An item with [children] becomes an expandable
/// group (disclosure) whose submenu lists those children.
@immutable
class DsNavItem {
  const DsNavItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.section,
    this.children = const [],
    this.initiallyExpanded = false,
    this.selectParentOnTap = false,
  });

  final String id;
  final String label;

  /// Leading icon. Submenu children may omit it for the compact shadcn/ui
  /// sub-button look; top-level items should always provide one.
  final IconData? icon;
  final String? badge;

  /// Optional static group label rendered above the item (expanded mode only).
  final String? section;

  /// Submenu entries. When non-empty the item renders as an expandable group.
  final List<DsNavItem> children;

  /// Whether the submenu starts expanded (uncontrolled expansion only).
  final bool initiallyExpanded;

  /// For groups: when true, tapping the group also reports [id] through
  /// `onSelected` (in addition to toggling the submenu). When false (default),
  /// tapping a group only expands or collapses it.
  final bool selectParentOnTap;

  bool get hasChildren => children.isNotEmpty;

  /// Whether [id] is this item or any descendant.
  bool containsId(String? id) {
    if (id == null) return false;
    if (this.id == id) return true;
    return children.any((child) => child.containsId(id));
  }
}

enum DsSideNavTone { surface, brand, inverse }

/// What a group does when activated in the large-icon rail (collapsed) style.
enum DsRailSubmenuBehavior {
  /// Open a flyout panel next to the rail item listing the submenu children.
  flyout,

  /// Ask the surrounding [DsSideNavPanel] to widen the column to the expanded
  /// style and open the submenu inline. Without a panel
  /// ([DsSideNav.onRailExpandRequested] is null) the rail falls back to the
  /// flyout.
  expandInline,
}

class DsTopBar extends StatelessWidget implements PreferredSizeWidget {
  const DsTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.breadcrumb,
    this.leading,
    this.search,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final String? breadcrumb;
  final Widget? leading;
  final Widget? search;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      height: 60,
      padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.lg),
      decoration: BoxDecoration(
        color: paint.colors.surface,
        border: Border(bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: paint.brand.spacing.sm),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (breadcrumb != null)
                  Text(
                    breadcrumb!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: paint.colors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: paint.colors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (subtitle != null && breadcrumb == null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: paint.colors.muted, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (search != null) ...[
            SizedBox(width: paint.brand.spacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: search!,
            ),
          ],
          if (actions.isNotEmpty) ...[
            SizedBox(width: paint.brand.spacing.md),
            Wrap(
              spacing: paint.brand.spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Side navigation with optional expandable submenus.
///
/// Selection is controlled: pass [selectedId] and react to [onSelected].
/// Items with [DsNavItem.children] render as expandable groups. Expansion is
/// uncontrolled by default (see [DsNavItem.initiallyExpanded]) or controlled
/// through [expandedIds] and [onExpandedChanged]. A group auto-expands when
/// the selection moves to one of its descendants from outside, and shows an
/// active indicator while it contains the selected item.
///
/// In [collapsed] (rail) mode a group opens a flyout menu with its children.
class DsSideNav extends StatefulWidget {
  const DsSideNav({
    super.key,
    required this.items,
    required this.selectedId,
    this.onSelected,
    this.collapsed = false,
    this.tone = DsSideNavTone.surface,
    this.header,
    this.footer,
    this.expandedIds,
    this.onExpandedChanged,
    this.width = 272,
    this.railWidth = 88,
    this.fillWidth = false,
    this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout,
    this.onRailExpandRequested,
  });

  final List<DsNavItem> items;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final bool collapsed;
  final DsSideNavTone tone;
  final Widget? header;
  final Widget? footer;

  /// Controlled set of expanded group ids. When null, expansion is managed
  /// internally.
  final Set<String>? expandedIds;

  /// Called with the next set of expanded group ids whenever a group is
  /// toggled or auto-expanded because a descendant became selected.
  final ValueChanged<Set<String>>? onExpandedChanged;

  /// Width in expanded mode.
  final double width;

  /// Width of the collapsed rail (large icon with the label underneath).
  final double railWidth;

  /// When true the navigation fills the width given by its parent instead of
  /// using [width] or [railWidth]. Used by [DsSideNavPanel] while resizing.
  final bool fillWidth;

  /// Behavior of groups in the rail style. Defaults to
  /// [DsRailSubmenuBehavior.flyout].
  final DsRailSubmenuBehavior railSubmenuBehavior;

  /// Called with the group id when a rail group is activated and
  /// [railSubmenuBehavior] is [DsRailSubmenuBehavior.expandInline].
  final ValueChanged<String>? onRailExpandRequested;

  @override
  State<DsSideNav> createState() => _DsSideNavState();
}

class _NavColors {
  const _NavColors({
    required this.bg,
    required this.fg,
    required this.muted,
    required this.divider,
    required this.activeBg,
    required this.activeFg,
    required this.hoverBg,
    required this.guide,
  });

  final Color bg;
  final Color fg;
  final Color muted;
  final Color divider;
  final Color activeBg;
  final Color activeFg;
  final Color hoverBg;
  final Color guide;
}

class _DsSideNavState extends State<DsSideNav> {
  late Set<String> _internalExpanded;
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, MenuController> _menuControllers = {};

  @override
  void initState() {
    super.initState();
    _internalExpanded = {
      ..._initiallyExpanded(widget.items),
      ..._ancestorsOf(widget.items, widget.selectedId),
    };
  }

  @override
  void didUpdateWidget(covariant DsSideNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collapsed != widget.collapsed) _selfExpanded = false;
    if (oldWidget.selectedId != widget.selectedId) {
      final ancestors = _ancestorsOf(widget.items, widget.selectedId);
      final missing = ancestors.difference(_expanded);
      if (missing.isNotEmpty) {
        final next = {..._expanded, ...missing};
        if (widget.expandedIds == null) {
          _internalExpanded = next;
        }
        final callback = widget.onExpandedChanged;
        if (callback != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) callback(next);
          });
        }
      }
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Set<String> get _expanded => widget.expandedIds ?? _internalExpanded;

  static Set<String> _initiallyExpanded(List<DsNavItem> items) {
    final result = <String>{};
    for (final item in items) {
      if (item.hasChildren && item.initiallyExpanded) result.add(item.id);
      result.addAll(_initiallyExpanded(item.children));
    }
    return result;
  }

  /// Ids of the groups that contain [id] as a descendant (not [id] itself).
  static Set<String> _ancestorsOf(List<DsNavItem> items, String id) {
    for (final item in items) {
      if (item.id == id) return <String>{};
      if (item.children.any((child) => child.containsId(id))) {
        return {item.id, ..._ancestorsOf(item.children, id)};
      }
    }
    return <String>{};
  }

  FocusNode _focusFor(String id) => _focusNodes.putIfAbsent(id, () => FocusNode(debugLabel: 'DsSideNav:$id'));

  MenuController _menuFor(String id) => _menuControllers.putIfAbsent(id, MenuController.new);

  void _setExpanded(String id, bool expanded) {
    final next = {..._expanded};
    if (expanded) {
      next.add(id);
    } else {
      next.remove(id);
    }
    if (next.length == _expanded.length && next.containsAll(_expanded)) return;
    if (widget.expandedIds == null) {
      setState(() => _internalExpanded = next);
    }
    widget.onExpandedChanged?.call(next);
  }

  void _toggle(DsNavItem item) {
    _setExpanded(item.id, !_expanded.contains(item.id));
    if (item.selectParentOnTap) widget.onSelected?.call(item.id);
  }

  void _select(DsNavItem item) => widget.onSelected?.call(item.id);

  _NavColors _colors(DsPaint paint) {
    final tone = widget.tone;
    final bg = switch (tone) {
      DsSideNavTone.brand => paint.colors.primary,
      DsSideNavTone.inverse => paint.colors.ink,
      DsSideNavTone.surface => paint.colors.surface,
    };
    final fg = tone == DsSideNavTone.surface ? paint.colors.ink : paint.colors.onPrimary;
    final muted = tone == DsSideNavTone.surface ? paint.colors.muted : fg.withValues(alpha: 0.72);
    final divider = tone == DsSideNavTone.surface ? paint.colors.border : fg.withValues(alpha: 0.14);
    final high = paint.colors.isHighContrast;
    final activeBg = tone == DsSideNavTone.surface
        ? paint.colors.primary.withValues(alpha: high ? 0.22 : 0.12)
        : fg.withValues(alpha: 0.18);
    final activeFg = tone == DsSideNavTone.surface ? paint.colors.primary : fg;
    final hoverBg = tone == DsSideNavTone.surface
        ? paint.colors.ink.withValues(alpha: high ? 0.12 : 0.06)
        : fg.withValues(alpha: 0.10);
    final guide = tone == DsSideNavTone.surface
        ? (high ? paint.colors.ink : paint.colors.border)
        : fg.withValues(alpha: high ? 0.6 : 0.24);
    return _NavColors(
      bg: bg,
      fg: fg,
      muted: muted,
      divider: divider,
      activeBg: activeBg,
      activeFg: activeFg,
      hoverBg: hoverBg,
      guide: guide,
    );
  }

  // ----- Keyboard navigation (WAI-ARIA tree-like) -----

  List<_VisibleNavEntry> _visibleEntries() {
    final result = <_VisibleNavEntry>[];
    void walk(List<DsNavItem> items, int depth, DsNavItem? parent) {
      for (final item in items) {
        result.add(_VisibleNavEntry(item: item, depth: depth, parent: parent));
        if (!_rail && item.hasChildren && _expanded.contains(item.id)) {
          walk(item.children, depth + 1, item);
        }
      }
    }

    walk(widget.items, 0, null);
    return result;
  }

  void _focusEntry(_VisibleNavEntry entry) {
    final node = _focusFor(entry.item.id);
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 120), alignment: 0.5);
    }
  }

  KeyEventResult _onKey(String id, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final entries = _visibleEntries();
    final index = entries.indexWhere((entry) => entry.item.id == id);
    if (index < 0) return KeyEventResult.ignored;
    final entry = entries[index];
    final item = entry.item;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final expandKey = rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;
    final collapseKey = rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;
    final isGroup = item.hasChildren;
    final isExpanded = isGroup && _expanded.contains(item.id);

    if (key == LogicalKeyboardKey.arrowDown) {
      if (index + 1 < entries.length) _focusEntry(entries[index + 1]);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (index > 0) _focusEntry(entries[index - 1]);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      if (entries.isNotEmpty) _focusEntry(entries.first);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      if (entries.isNotEmpty) _focusEntry(entries.last);
      return KeyEventResult.handled;
    }
    if (key == expandKey) {
      if (_rail) {
        if (isGroup) _activateRailGroup(item, _menuFor(item.id));
        return KeyEventResult.handled;
      }
      if (isGroup && !isExpanded) {
        _setExpanded(item.id, true);
      } else if (isGroup && isExpanded && index + 1 < entries.length) {
        _focusEntry(entries[index + 1]);
      }
      return KeyEventResult.handled;
    }
    if (key == collapseKey) {
      if (_rail) return KeyEventResult.handled;
      if (isGroup && isExpanded) {
        _setExpanded(item.id, false);
      } else if (entry.parent != null) {
        final parent = entry.parent!;
        _setExpanded(parent.id, false);
        _focusFor(parent.id).requestFocus();
      }
      return KeyEventResult.handled;
    }
    // Enter and Space are activated by the row's InkWell (ActivateIntent),
    // which calls the same onTap as a pointer click.
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final colors = _colors(paint);
    String? lastSection;

    final rows = <Widget>[];
    for (final item in widget.items) {
      if (!_rail && item.section != null && item.section != lastSection) {
        rows.add(
          Padding(
            padding: EdgeInsets.fromLTRB(
              paint.brand.spacing.sm,
              lastSection == null ? 4 : 14,
              paint.brand.spacing.sm,
              6,
            ),
            child: Text(
              item.section!.toUpperCase(),
              style: TextStyle(
                color: colors.muted.withValues(alpha: 0.8),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
        );
      }
      if (item.section != null) lastSection = item.section;
      rows.add(_buildTopLevel(context, paint, colors, item));
    }

    return Container(
      width: widget.fillWidth
          ? double.infinity
          : _rail
              ? widget.railWidth
              : widget.width,
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border(right: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Column(
        children: [
          if (widget.header != null)
            Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: _rail ? 12 : paint.brand.spacing.md),
              alignment: _rail ? Alignment.center : Alignment.centerLeft,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.divider, width: paint.borderWidth)),
              ),
              child: widget.header!,
            ),
          Expanded(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: 'Navigation',
              child: FocusTraversalGroup(
                policy: WidgetOrderTraversalPolicy(),
                child: ListView(
                  padding: EdgeInsets.all(paint.brand.spacing.sm + 2),
                  children: rows,
                ),
              ),
            ),
          ),
          if (widget.footer != null)
            Container(
              padding: EdgeInsets.all(paint.brand.spacing.sm + 2),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.divider, width: paint.borderWidth)),
              ),
              child: widget.footer!,
            ),
        ],
      ),
    );
  }

  Widget _buildTopLevel(BuildContext context, DsPaint paint, _NavColors colors, DsNavItem item) {
    if (_rail) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: item.hasChildren
            ? _buildRailGroup(context, paint, colors, item)
            : _buildRailLeaf(context, paint, colors, item),
      );
    }
    if (!item.hasChildren) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: _NavRow(
          item: item,
          depth: 0,
          tooltipsEnabled: _openFlyouts == 0,
          selected: item.id == widget.selectedId,
          paint: paint,
          colors: colors,
          focusNode: _focusFor(item.id),
          onKey: (event) => _onKey(item.id, event),
          onTap: widget.onSelected == null ? null : () => _select(item),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: _buildGroup(context, paint, colors, item, 0),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    DsPaint paint,
    _NavColors colors,
    DsNavItem item,
    int depth,
  ) {
    final expanded = _expanded.contains(item.id);
    final containsSelected =
        item.id != widget.selectedId && item.children.any((child) => child.containsId(widget.selectedId));
    final duration = MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavRow(
          item: item,
          depth: depth,
          tooltipsEnabled: _openFlyouts == 0,
          selected: item.id == widget.selectedId,
          containsSelected: containsSelected,
          expanded: expanded,
          paint: paint,
          colors: colors,
          focusNode: _focusFor(item.id),
          onKey: (event) => _onKey(item.id, event),
          onTap: () => _toggle(item),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? _buildSubmenu(context, paint, colors, item, depth + 1)
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmenu(
    BuildContext context,
    DsPaint paint,
    _NavColors colors,
    DsNavItem parent,
    int depth,
  ) {
    // Guide line sits under the centre of the parent's icon.
    final guideX = paint.brand.spacing.sm + 2 + 9.5 + (depth - 1) * 14;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: parent.label,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 4),
        child: Stack(
          children: [
            Positioned(
              left: guideX,
              top: 2,
              bottom: 2,
              child: Container(
                width: paint.colors.isHighContrast ? 2 : 1,
                decoration: BoxDecoration(
                  color: colors.guide,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final child in parent.children)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: child.hasChildren
                        ? _buildGroup(context, paint, colors, child, depth)
                        : _NavRow(
                            item: child,
                            depth: depth,
                          tooltipsEnabled: _openFlyouts == 0,
                            selected: child.id == widget.selectedId,
                            paint: paint,
                            colors: colors,
                            focusNode: _focusFor(child.id),
                            onKey: (event) => _onKey(child.id, event),
                            onTap: widget.onSelected == null ? null : () => _select(child),
                          ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _openFlyouts = 0;
  bool _selfExpanded = false;
  String? _pendingFocusId;

  bool get _rail => widget.collapsed && !_selfExpanded;

  bool get _railExpandInline =>
      widget.railSubmenuBehavior == DsRailSubmenuBehavior.expandInline;

  void _activateRailGroup(DsNavItem item, MenuController menu) {
    if (_railExpandInline) {
      _setExpanded(item.id, true);
      if (widget.onRailExpandRequested != null) {
        widget.onRailExpandRequested!(item.id);
      } else {
        setState(() => _selfExpanded = true);
      }
      _pendingFocusId = item.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final id = _pendingFocusId;
        _pendingFocusId = null;
        if (mounted && id != null && !_rail) _focusFor(id).requestFocus();
      });
      return;
    }
    menu.isOpen ? menu.close() : menu.open();
  }

  Widget _buildRailLeaf(BuildContext context, DsPaint paint, _NavColors colors, DsNavItem item) {
    return _NavRow(
        item: item,
        depth: 0,
        selected: item.id == widget.selectedId,
        collapsed: true,
        tooltipsEnabled: _openFlyouts == 0,
        paint: paint,
        colors: colors,
        focusNode: _focusFor(item.id),
        onKey: (event) => _onKey(item.id, event),
        onTap: widget.onSelected == null ? null : () => _select(item),
    );
  }

  Widget _buildRailGroup(BuildContext context, DsPaint paint, _NavColors colors, DsNavItem item) {
    final controller = _menuFor(item.id);
    final containsSelected = item.containsId(widget.selectedId);
    final entries = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        child: Text(
          item.label,
          style: TextStyle(
            color: paint.colors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    ];
    void addChildren(List<DsNavItem> children, int depth) {
      for (final child in children) {
        if (child.hasChildren) {
          entries.add(
            Padding(
              padding: EdgeInsets.fromLTRB(12.0 + depth * 12, 6, 12, 4),
              child: Text(
                child.label,
                style: TextStyle(color: paint.colors.muted, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          );
          addChildren(child.children, depth + 1);
          continue;
        }
        final selected = child.id == widget.selectedId;
        entries.add(
          MenuItemButton(
            onPressed: widget.onSelected == null ? null : () => _select(child),
            leadingIcon: child.icon == null
                ? null
                : Icon(child.icon, size: 17, color: selected ? paint.colors.primary : paint.colors.muted),
            trailingIcon: selected ? Icon(Icons.check, size: 16, color: paint.colors.primary) : null,
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (selected) return paint.colors.primary.withValues(alpha: 0.12);
                if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
                  return paint.colors.ink.withValues(alpha: 0.06);
                }
                return Colors.transparent;
              }),
            ),
            child: Text(
              child.label,
              style: TextStyle(
                color: selected ? paint.colors.ink : paint.colors.ink.withValues(alpha: 0.86),
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      }
    }

    addChildren(item.children, 0);

    return MenuAnchor(
      controller: controller,
      onOpen: () => setState(() => _openFlyouts++),
      onClose: () => setState(() => _openFlyouts = (_openFlyouts - 1).clamp(0, 1 << 20)),
      // Open to the right of the rail item, top-aligned with it.
      alignmentOffset: const Offset(14, 0),
      style: MenuStyle(
        alignment: AlignmentDirectional.topEnd,
        backgroundColor: WidgetStatePropertyAll(paint.colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStatePropertyAll(BorderSide(color: paint.colors.border, width: paint.borderWidth)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: paint.shape)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4, horizontal: 4)),
        minimumSize: const WidgetStatePropertyAll(Size(200, 0)),
      ),
      menuChildren: [
        DsCatalogScope(look: paint.look, contrast: paint.colors.contrast, child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: entries,
        )),
      ],
      builder: (context, menu, _) {
        return Semantics(
          expanded: menu.isOpen,
          child: _NavRow(
              item: item,
              depth: 0,
              selected: item.id == widget.selectedId,
              containsSelected: containsSelected && item.id != widget.selectedId,
              collapsed: true,
              tooltipsEnabled: !menu.isOpen && _openFlyouts == 0,
              paint: paint,
              colors: colors,
              focusNode: _focusFor(item.id),
              onKey: (event) => _onKey(item.id, event),
              onTap: () {
                _activateRailGroup(item, menu);
                if (item.selectParentOnTap) widget.onSelected?.call(item.id);
              },
          ),
        );
      },
    );
  }
}

class _VisibleNavEntry {
  const _VisibleNavEntry({required this.item, required this.depth, required this.parent});

  final DsNavItem item;
  final int depth;
  final DsNavItem? parent;
}

/// One focusable navigation row (top-level item, group header or submenu child).
class _NavRow extends StatefulWidget {
  const _NavRow({
    required this.item,
    required this.depth,
    required this.selected,
    required this.paint,
    required this.colors,
    required this.focusNode,
    required this.onKey,
    required this.onTap,
    this.containsSelected = false,
    this.expanded,
    this.collapsed = false,
    this.tooltipsEnabled = true,
  });

  final DsNavItem item;
  final int depth;
  final bool selected;
  final bool containsSelected;
  final bool? expanded;
  final bool collapsed;

  /// Whether the label tooltip may appear when the label is truncated.
  final bool tooltipsEnabled;
  final DsPaint paint;
  final _NavColors colors;
  final FocusNode focusNode;
  final KeyEventResult Function(KeyEvent event) onKey;
  final VoidCallback? onTap;

  @override
  State<_NavRow> createState() => _NavRowState();
}

class _NavRowState extends State<_NavRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final paint = widget.paint;
    final colors = widget.colors;
    final item = widget.item;
    final selected = widget.selected;
    final isGroup = widget.expanded != null;
    final emphasized = selected || widget.containsSelected;
    final high = paint.colors.isHighContrast;
    final isChild = widget.depth > 0;

    // Same subtle selected treatment in the expanded and rail styles.
    final Color background = selected || (widget.containsSelected && widget.collapsed)
        ? colors.activeBg
        : Colors.transparent;

    final iconColor = emphasized ? colors.activeFg : colors.muted;
    final textColor = selected
        ? (widget.depth == 0 ? colors.fg : colors.fg)
        : widget.containsSelected
            ? colors.fg
            : colors.muted;

    final showFocus = _focused && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    Widget? leading;
    if (widget.collapsed) {
      leading = Icon(item.icon ?? Icons.circle_outlined, size: 24, color: iconColor);
    } else if (item.icon != null) {
      leading = Icon(item.icon, size: isChild ? 17 : 19, color: iconColor);
    } else if (isChild) {
      leading = SizedBox(
        width: 17,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: selected ? 6 : 4,
            height: selected ? 6 : 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.activeFg : colors.muted.withValues(alpha: 0.55),
            ),
          ),
        ),
      );
    }

    final railColumn = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading!,
              const SizedBox(height: 4),
              _OverflowTooltip(
                message: item.label,
                enabled: widget.tooltipsEnabled,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 10.5,
                  height: 1.15,
                  fontWeight: selected || widget.containsSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          );
    final content = widget.collapsed
        ? (item.hasChildren
            ? Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  railColumn,
                  Positioned(
                    top: -4,
                    right: -2,
                    child: Icon(
                      Icons.chevron_right,
                      key: ValueKey('ds-side-nav-submenu-indicator-${item.id}'),
                      size: 13,
                      color: emphasized ? colors.activeFg : colors.muted,
                    ),
                  ),
                ],
              )
            : railColumn)
        : Row(
            children: [
              leading,
              SizedBox(width: paint.brand.spacing.sm + 2),
              Expanded(
                child: _OverflowTooltip(
                  message: item.label,
                  enabled: widget.tooltipsEnabled,
                  maxLines: 1,
                  style: TextStyle(
                    color: textColor,
                    fontSize: isChild ? 13 : 13.5,
                    fontWeight: selected
                        ? FontWeight.w700
                        : widget.containsSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                  ),
                ),
              ),
              if (item.badge != null)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? paint.colors.primary : paint.colors.border.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    item.badge!,
                    style: TextStyle(
                      color: selected ? paint.colors.onPrimary : colors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (isGroup) ...[
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: widget.expanded! ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.chevron_right,
                    size: 17,
                    color: widget.containsSelected ? colors.fg : colors.muted,
                  ),
                ),
              ],
            ],
          );

    // Submenu children are indented past the guide line.
    final leftInset = isChild ? 30.0 + (widget.depth - 1) * 14 : 0.0;

    final row = Padding(
      padding: EdgeInsets.only(left: leftInset),
      child: Semantics(
        button: true,
        selected: selected,
        expanded: widget.expanded,
        label: widget.collapsed ? item.label : null,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (node, event) => widget.onKey(event),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: paint.controlShape,
              border: Border.all(
                color: showFocus
                    ? paint.colors.focus
                    : selected && high
                        ? colors.activeFg
                        : Colors.transparent,
                width: showFocus ? paint.focusWidth : (selected && high ? paint.borderWidth : 1),
              ),
              boxShadow: showFocus && !high
                  ? [BoxShadow(color: paint.colors.focus.withValues(alpha: 0.22), blurRadius: 0, spreadRadius: 2)]
                  : null,
            ),
            child: Material(
              color: background,
              borderRadius: paint.controlShape,
              child: InkWell(
                key: ValueKey('ds-side-nav-${item.id}'),
                focusNode: widget.focusNode,
                onTap: widget.onTap,
                onFocusChange: (value) {
                  if (mounted) setState(() => _focused = value);
                },
                borderRadius: paint.controlShape,
                hoverColor: colors.hoverBg,
                focusColor: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.collapsed ? 4 : paint.brand.spacing.sm + 2,
                    vertical: widget.collapsed ? 8 : (isChild ? 7 : 8),
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return row;
  }
}

class DsFooter extends StatelessWidget {
  const DsFooter({
    super.key,
    required this.text,
    this.actions = const [],
    this.status,
  });

  final String text;
  final List<Widget> actions;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: paint.brand.spacing.lg,
        vertical: paint.brand.spacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: paint.colors.surface,
        border: Border(top: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: paint.brand.spacing.md,
        runSpacing: paint.brand.spacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: TextStyle(color: paint.colors.muted, fontSize: 12)),
              if (status != null) ...[
                SizedBox(width: paint.brand.spacing.sm),
                status!,
              ],
            ],
          ),
          if (actions.isNotEmpty)
            Wrap(
              spacing: paint.brand.spacing.md,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
        ],
      ),
    );
  }
}


enum DsDrawerSide { right, left }

/// Slide-over side panel for details, filters, or secondary workflows.
Future<T?> showDsDrawer<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  List<Widget> actions = const [],
  DsDrawerSide side = DsDrawerSide.right,
  double width = 420,
  String? barrierLabel,
  String? closeTooltip,
}) {
  final scope = DsCatalogScope.maybeOf(context);
  final material = dsMaterialLocalizations(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel ?? 'Close drawer',
    barrierColor: Colors.black.withValues(alpha: 0.5),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, _, _) {
      final paint = DsPaint.of(dialogContext);
      final isRight = side == DsDrawerSide.right;
      final panel = Align(
        alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
        child: Material(
          color: paint.colors.surface,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: paint.colors.surface,
                  border: Border(
                    left: isRight
                        ? BorderSide(color: paint.colors.border, width: paint.borderWidth)
                        : BorderSide.none,
                    right: !isRight
                        ? BorderSide(color: paint.colors.border, width: paint.borderWidth)
                        : BorderSide.none,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: paint.brand.spacing.lg,
                        vertical: paint.brand.spacing.md,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    color: paint.colors.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle,
                                    style: TextStyle(color: paint.colors.muted, fontSize: 13),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          DsIconButton(
                            icon: Icons.close,
                            tooltip: closeTooltip ??
                                material?.closeButtonTooltip ??
                                'Close',
                            size: 32,
                            onPressed: () => Navigator.of(dialogContext).pop(),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(paint.brand.spacing.lg),
                        child: builder(dialogContext),
                      ),
                    ),
                    if (actions.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: paint.brand.spacing.lg,
                          vertical: paint.brand.spacing.md,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: paint.colors.border, width: paint.borderWidth),
                          ),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: paint.brand.spacing.sm,
                          children: actions,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      if (scope == null) return panel;
      return DsCatalogScope(look: scope.look, contrast: scope.contrast, child: panel);
    },
    transitionBuilder: (_, animation, _, child) {
      final begin = side == DsDrawerSide.right ? const Offset(1, 0) : const Offset(-1, 0);
      return SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      );
    },
  );
}


@immutable
class DsCommandItem {
  const DsCommandItem({
    required this.id,
    required this.label,
    required this.icon,
    this.group = 'General',
    this.subtitle,
    this.shortcut,
    this.onSelected,
  });

  final String id;
  final String label;
  final IconData icon;
  final String group;
  final String? subtitle;
  final String? shortcut;
  final VoidCallback? onSelected;
}

/// Cmd+K quick-search and command launcher panel.
class DsCommandPalette extends StatefulWidget {
  const DsCommandPalette({
    super.key,
    required this.items,
    this.hint = 'Type a command or search…',
    this.emptyLabel = 'No matching commands',
    this.onCommandSelected,
  });

  final List<DsCommandItem> items;
  final String hint;
  final String emptyLabel;
  final ValueChanged<DsCommandItem>? onCommandSelected;

  @override
  State<DsCommandPalette> createState() => _DsCommandPaletteState();
}

class _DsCommandPaletteState extends State<DsCommandPalette> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.items
        : widget.items.where((item) {
            return item.label.toLowerCase().contains(q) ||
                item.group.toLowerCase().contains(q) ||
                (item.subtitle?.toLowerCase().contains(q) ?? false);
          }).toList();

    final grouped = <String, List<DsCommandItem>>{};
    for (final item in filtered) {
      grouped.putIfAbsent(item.group, () => []).add(item);
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560, maxHeight: 440),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paint.colors.surface,
          borderRadius: paint.shape,
          border: Border.all(color: paint.colors.border, width: paint.borderWidth),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: paint.colors.isDark ? 0.45 : 0.14),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: paint.shape,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 19, color: paint.colors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        autofocus: false,
                        onChanged: (v) => setState(() => _query = v),
                        style: TextStyle(color: paint.colors.ink, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: widget.hint,
                          hintStyle: TextStyle(color: paint.colors.muted, fontSize: 14),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: paint.colors.canvas,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: paint.colors.border),
                      ),
                      child: Text(
                        'ESC',
                        style: TextStyle(color: paint.colors.muted, fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(28),
                        child: Center(
                          child: Text(widget.emptyLabel, style: TextStyle(color: paint.colors.muted, fontSize: 13)),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        children: [
                          for (final entry in grouped.entries) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                              child: Text(
                                entry.key.toUpperCase(),
                                style: TextStyle(
                                  color: paint.colors.muted,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            for (final item in entry.value)
                              Material(
                                color: Colors.transparent,
                                borderRadius: paint.controlShape,
                                child: InkWell(
                                  borderRadius: paint.controlShape,
                                  hoverColor: paint.colors.ink.withValues(alpha: dsOpacity.hover),
                                  onTap: () {
                                    item.onSelected?.call();
                                    widget.onCommandSelected?.call(item);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                    child: Row(
                                      children: [
                                        Icon(item.icon, size: 18, color: paint.colors.muted),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.label,
                                                style: TextStyle(
                                                  color: paint.colors.ink,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              if (item.subtitle != null)
                                                Text(
                                                  item.subtitle!,
                                                  style: TextStyle(color: paint.colors.muted, fontSize: 12),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (item.shortcut != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: paint.colors.canvas,
                                              borderRadius: BorderRadius.circular(5),
                                              border: Border.all(color: paint.colors.border),
                                            ),
                                            child: Text(
                                              item.shortcut!,
                                              style: TextStyle(
                                                color: paint.colors.muted,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens [DsCommandPalette] inside a centered modal dialog.
Future<DsCommandItem?> showDsCommandPalette(
  BuildContext context, {
  required List<DsCommandItem> items,
  String hint = 'Type a command or search…',
}) {
  final scope = DsCatalogScope.maybeOf(context);
  return showDialog<DsCommandItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (dialogContext) {
      final dialog = Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(24),
        child: DsCommandPalette(
          items: items,
          hint: hint,
          onCommandSelected: (item) => Navigator.of(dialogContext).pop(item),
        ),
      );
      if (scope == null) return dialog;
      return DsCatalogScope(look: scope.look, contrast: scope.contrast, child: dialog);
    },
  );
}

@immutable
class DsTimelineItem {
  const DsTimelineItem({
    required this.title,
    required this.timestamp,
    this.description,
    this.tone = DsTone.primary,
    this.icon,
    this.trailing,
  });

  final String title;
  final String timestamp;
  final String? description;
  final DsTone tone;
  final IconData? icon;
  final Widget? trailing;
}

/// Vertical activity and audit timeline with tone markers and connector line.
class DsTimeline extends StatelessWidget {
  const DsTimeline({
    super.key,
    required this.items,
  });

  final List<DsTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: paint.soft(items[i].tone),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: paint.tone(items[i].tone).withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                        ),
                        child: items[i].icon != null
                            ? Icon(items[i].icon, size: 13, color: paint.tone(items[i].tone))
                            : Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: paint.tone(items[i].tone),
                                  shape: BoxShape.circle,
                                ),
                              ),
                      ),
                      if (i < items.length - 1)
                        Expanded(
                          child: Container(
                            width: 1.5,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: paint.colors.border,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < items.length - 1 ? 18 : 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                items[i].title,
                                style: TextStyle(
                                  color: paint.colors.ink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              items[i].timestamp,
                              style: TextStyle(
                                color: paint.colors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        if (items[i].description != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            items[i].description!,
                            style: TextStyle(
                              color: paint.colors.muted,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                        if (items[i].trailing != null) ...[
                          const SizedBox(height: 8),
                          items[i].trailing!,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Label that shows a design-system styled tooltip only when the text is
/// actually truncated (and [enabled] is true).
class _OverflowTooltip extends StatelessWidget {
  const _OverflowTooltip({
    required this.message,
    required this.style,
    required this.maxLines,
    required this.enabled,
    this.textAlign,
  });

  final String message;
  final TextStyle style;
  final int maxLines;
  final bool enabled;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      maxLines: maxLines,
      textAlign: textAlign,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (!enabled) return text;
    return LayoutBuilder(
      builder: (context, constraints) {
        var truncated = false;
        if (constraints.maxWidth.isFinite) {
          final painter = TextPainter(
            text: TextSpan(text: message, style: style),
            maxLines: maxLines,
            textAlign: textAlign ?? TextAlign.start,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          truncated = painter.didExceedMaxLines ||
              (maxLines == 1 && painter.width > constraints.maxWidth + 0.5);
        }
        if (!truncated) return text;
        return DsTooltip(
          message: message,
          preferBelow: false,
          child: text,
        );
      },
    );
  }
}
