part of '../ds_contract.dart';

enum DsSize { sm, md, lg }

enum DsButtonVariant { primary, secondary, outline, ghost, destructive }

enum DsFieldStyle { outlined, labelAbove }

enum DsFieldVariant { outline, filled, underline }

enum DsIconButtonVariant { ghost, outline, filled }

enum DsChipKind { status, filter }

enum DsAvatarSize { sm, md, lg }

enum DsSpinnerSize { sm, md, lg }

enum DsSegmentedStyle { pill, underline }

enum DsTabsStyle { underline, pills }

enum DsModalPlacement { dialog, sheet }

enum DsTableStatus { ready, loading, empty }

enum DsDateTimeMode { date, time, range }

@immutable
class DsSelectItem<T> {
  const DsSelectItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

@immutable
class DsRadioOption<T> {
  const DsRadioOption({required this.value, required this.label});

  final T value;
  final String label;
}

@immutable
class DsSegment<T> {
  const DsSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

@immutable
class DsTabItem {
  const DsTabItem({required this.id, required this.label, this.icon});

  final String id;
  final String label;
  final IconData? icon;
}

@immutable
class DsAccordionItem {
  const DsAccordionItem({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;
}

@immutable
class DsBreadcrumbItem {
  const DsBreadcrumbItem({required this.label, this.onTap, this.icon});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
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

@immutable
class DsTableColumn {
  const DsTableColumn({required this.label, this.sortable = true});

  final String label;
  final bool sortable;
}

@immutable
class DsDateTimeRange {
  const DsDateTimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}
