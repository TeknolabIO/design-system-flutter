import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'atoms.dart';
import 'look.dart';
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
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(cancelLabel)),
              SizedBox(width: paint.brand.spacing.sm),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: destructive ? paint.colors.danger : paint.colors.primary,
                  foregroundColor: destructive ? Colors.white : paint.colors.onPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmLabel),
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
    this.tooltip = 'Open menu',
  });

  final List<DsMenuItem> items;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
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
          tooltip: tooltip,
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
  final int? page;
  final int? pageCount;
  final int? totalCount;
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    Widget body;
    if (status == DsTableStatus.loading) {
      body = const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: DsSpinner(label: 'Loading rows')),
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

const List<String> _kMonthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _kShortMonthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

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
  });

  final DsDateTimeMode mode;
  final DateTime? initialDate;
  final DsDateTimeRange? initialRange;
  final TimeOfDay? initialTime;
  final ValueChanged<DateTime>? onDateChanged;
  final ValueChanged<DsDateTimeRange>? onRangeChanged;
  final ValueChanged<TimeOfDay>? onTimeChanged;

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

  String _formatShort(DateTime d) =>
      '${_kShortMonthNames[d.month - 1]} ${d.day}, ${d.year}';

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    if (widget.mode == DsDateTimeMode.time) {
      final hh = _time.hour.toString().padLeft(2, '0');
      final mm = _time.minute.toString().padLeft(2, '0');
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
                    '$hh:$mm',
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
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = firstWeekday - 1;
    final cells = leading + daysInMonth;
    final monthLabel = '${_kMonthNames[_month.month - 1]} ${_month.year}';

    String? summary;
    if (widget.mode == DsDateTimeMode.range) {
      if (_rangeStart != null && _rangeEnd != null) {
        summary = '${_formatShort(_rangeStart!)} – ${_formatShort(_rangeEnd!)}';
      } else if (_rangeStart != null) {
        summary = 'From ${_formatShort(_rangeStart!)} (pick end)';
      }
    } else if (_selected != null) {
      summary = 'Selected: ${_formatShort(_selected!)}';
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
                  tooltip: 'Previous month',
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
                  tooltip: 'Next month',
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
                for (final label in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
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
class DsNavItem {
  const DsNavItem({
    required this.id,
    required this.label,
    required this.icon,
    this.badge,
    this.section,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? badge;
  final String? section;
}

enum DsSideNavTone { surface, brand, inverse }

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

class DsSideNav extends StatelessWidget {
  const DsSideNav({
    super.key,
    required this.items,
    required this.selectedId,
    this.onSelected,
    this.collapsed = false,
    this.tone = DsSideNavTone.surface,
    this.header,
    this.footer,
  });

  final List<DsNavItem> items;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final bool collapsed;
  final DsSideNavTone tone;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final bg = switch (tone) {
      DsSideNavTone.brand => paint.colors.primary,
      DsSideNavTone.inverse => paint.colors.ink,
      DsSideNavTone.surface => paint.colors.surface,
    };
    final fg = tone == DsSideNavTone.surface ? paint.colors.ink : paint.colors.onPrimary;
    final muted = tone == DsSideNavTone.surface ? paint.colors.muted : fg.withValues(alpha: 0.72);
    final divider = tone == DsSideNavTone.surface
        ? paint.colors.border
        : fg.withValues(alpha: 0.14);

    String? lastSection;

    return Container(
      width: collapsed ? 72 : 248,
      decoration: BoxDecoration(
        color: bg,
        border: Border(right: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Column(
        children: [
          if (header != null)
            Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: collapsed ? 12 : paint.brand.spacing.md),
              alignment: collapsed ? Alignment.center : Alignment.centerLeft,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: divider, width: paint.borderWidth)),
              ),
              child: header!,
            ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(paint.brand.spacing.sm + 2),
              children: [
                for (final item in items) ...[
                  if (!collapsed && item.section != null && item.section != lastSection) ...[
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        paint.brand.spacing.sm,
                        lastSection == null ? 4 : 14,
                        paint.brand.spacing.sm,
                        6,
                      ),
                      child: Text(
                        (lastSection = item.section!).toUpperCase(),
                        style: TextStyle(
                          color: muted.withValues(alpha: 0.8),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Material(
                      color: item.id == selectedId
                          ? (tone == DsSideNavTone.surface
                              ? paint.colors.primary.withValues(alpha: 0.12)
                              : fg.withValues(alpha: 0.18))
                          : Colors.transparent,
                      borderRadius: paint.controlShape,
                      child: InkWell(
                        onTap: onSelected == null ? null : () => onSelected!(item.id),
                        borderRadius: paint.controlShape,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: collapsed ? 0 : paint.brand.spacing.sm + 2,
                            vertical: 9,
                          ),
                          child: Row(
                            mainAxisAlignment: collapsed
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              Icon(
                                item.icon,
                                size: 19,
                                color: item.id == selectedId
                                    ? (tone == DsSideNavTone.surface ? paint.colors.primary : fg)
                                    : muted,
                              ),
                              if (!collapsed) ...[
                                SizedBox(width: paint.brand.spacing.sm + 2),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: item.id == selectedId ? fg : muted,
                                      fontSize: 13.5,
                                      fontWeight: item.id == selectedId
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (item.badge != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.id == selectedId
                                          ? paint.colors.primary
                                          : paint.colors.border.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      item.badge!,
                                      style: TextStyle(
                                        color: item.id == selectedId
                                            ? paint.colors.onPrimary
                                            : muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (footer != null)
            Container(
              padding: EdgeInsets.all(paint.brand.spacing.sm + 2),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: divider, width: paint.borderWidth)),
              ),
              child: footer!,
            ),
        ],
      ),
    );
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
}) {
  final scope = DsCatalogScope.maybeOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close drawer',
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
                            tooltip: 'Close',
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
