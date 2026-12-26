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
        padding: EdgeInsets.all(24),
        child: Center(child: DsSpinner(label: 'Loading rows')),
      );
    } else if (status == DsTableStatus.empty || rows.isEmpty) {
      body = Padding(
        padding: EdgeInsets.all(paint.brand.spacing.lg),
        child: Center(child: Text(emptyLabel, style: TextStyle(color: paint.colors.muted))),
      );
    } else {
      body = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          sortColumnIndex: sortColumnIndex,
          sortAscending: sortAscending,
          headingTextStyle: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700),
          dataTextStyle: TextStyle(color: paint.colors.ink),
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
        ),
      );
    }

    return DsSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          body,
          if (page != null && pageCount != null)
            Padding(
              padding: EdgeInsets.all(paint.brand.spacing.sm),
              child: DsPagination(
                page: page!,
                pageCount: pageCount!,
                totalCount: totalCount,
                onPageChanged: onPageChanged,
              ),
            ),
        ],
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

  bool _inRange(DateTime day) {
    if (_rangeStart == null) return false;
    if (_rangeEnd == null) return _sameDay(day, _rangeStart!);
    return !day.isBefore(_rangeStart!) && !day.isAfter(_rangeEnd!);
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    if (widget.mode == DsDateTimeMode.time) {
      return DsSurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Time', style: TextStyle(color: paint.colors.muted)),
            SizedBox(height: paint.brand.spacing.sm),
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
                  child: Text(':', style: TextStyle(color: paint.colors.ink, fontSize: 20)),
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

    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = firstWeekday - 1;
    final cells = leading + daysInMonth;

    return DsSurfaceCard(
      child: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                DsIconButton(
                  icon: Icons.chevron_left,
                  tooltip: 'Previous month',
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Expanded(
                  child: Text(
                    '\${_month.year}-\${_month.month.toString().padLeft(2, "0")}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700),
                  ),
                ),
                DsIconButton(
                  icon: Icons.chevron_right,
                  tooltip: 'Next month',
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ],
            ),
            SizedBox(height: paint.brand.spacing.sm),
            Row(
              children: [
                for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: paint.colors.muted, fontSize: 12)),
                  ),
              ],
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
              itemBuilder: (context, index) {
                if (index < leading) return const SizedBox.shrink();
                final day = DateTime(_month.year, _month.month, index - leading + 1);
                final selected = widget.mode == DsDateTimeMode.range
                    ? _inRange(day)
                    : _selected != null && _sameDay(day, _selected!);
                return InkWell(
                  onTap: () => _pick(day),
                  customBorder: const CircleBorder(),
                  child: Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: selected ? paint.colors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '\${day.day}',
                      style: TextStyle(color: selected ? paint.colors.onPrimary : paint.colors.ink),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

@immutable
class DsNavItem {
  const DsNavItem({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;
}

enum DsSideNavTone { surface, brand, inverse }

class DsTopBar extends StatelessWidget implements PreferredSizeWidget {
  const DsTopBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.md),
      decoration: BoxDecoration(
        color: paint.colors.surface,
        border: Border(bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, SizedBox(width: paint.brand.spacing.sm)],
          Expanded(
            child: Text(title, style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          ...actions,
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
  });

  final List<DsNavItem> items;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final bool collapsed;
  final DsSideNavTone tone;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final bg = switch (tone) {
      DsSideNavTone.brand => paint.colors.primary,
      DsSideNavTone.inverse => paint.colors.ink,
      DsSideNavTone.surface => paint.colors.surface,
    };
    final fg = tone == DsSideNavTone.surface ? paint.colors.ink : paint.colors.onPrimary;
    final muted = tone == DsSideNavTone.surface ? paint.colors.muted : fg.withValues(alpha: 0.78);
    return Container(
      width: collapsed ? 72 : 240,
      decoration: BoxDecoration(
        color: bg,
        border: Border(right: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: ListView(
        padding: EdgeInsets.all(paint.brand.spacing.sm),
        children: [
          for (final item in items)
            Padding(
              padding: EdgeInsets.only(bottom: paint.brand.spacing.xs),
              child: InkWell(
                onTap: onSelected == null ? null : () => onSelected!(item.id),
                borderRadius: paint.shape,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm, vertical: paint.brand.spacing.sm),
                  decoration: BoxDecoration(
                    color: item.id == selectedId ? paint.colors.primary.withValues(alpha: tone == DsSideNavTone.surface ? 0.12 : 0.24) : Colors.transparent,
                    borderRadius: paint.shape,
                  ),
                  child: Row(
                    children: [
                      Icon(item.icon, color: item.id == selectedId ? (tone == DsSideNavTone.surface ? paint.colors.primary : fg) : muted),
                      if (!collapsed) ...[
                        SizedBox(width: paint.brand.spacing.sm),
                        Expanded(
                          child: Text(
                            item.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: item.id == selectedId ? fg : muted, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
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
  });

  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.md, vertical: paint.brand.spacing.sm),
      decoration: BoxDecoration(
        color: paint.colors.surface,
        border: Border(top: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(text, style: TextStyle(color: paint.colors.muted, fontSize: 12))),
          ...actions,
        ],
      ),
    );
  }
}
