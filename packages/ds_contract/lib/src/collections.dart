part of '../ds_contract.dart';

class DsRadioGroup<T> extends StatelessWidget {
  const DsRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    this.onChanged,
    this.label,
    this.enabled = true,
  });
  final List<DsRadioOption<T>> options;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    final values = [for (final item in options) item.value];
    return _control(
      enabled: active,
      label: active
          ? null
          : label ?? options.map((item) => item.label).join(', '),
      disabledValue: active
          ? null
          : options
                .where((item) => item.value == groupValue)
                .firstOrNull
                ?.label,
      previous: _move(values, groupValue, onChanged, -1),
      next: _move(values, groupValue, onChanged, 1),
      child: DsTierScope.of(context).renderers.radioGroup.build<T>(
        context,
        DsRadioGroupProps<T>(
          options: options,
          groupValue: groupValue,
          onChanged: active ? onChanged : null,
          label: label,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsRadioGroupProps<T> {
  const DsRadioGroupProps({
    required this.options,
    required this.groupValue,
    required this.onChanged,
    required this.label,
    required this.enabled,
  });
  final List<DsRadioOption<T>> options;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final bool enabled;
}

abstract interface class DsRadioGroupRenderer {
  Widget build<T>(BuildContext context, DsRadioGroupProps<T> props);
}

class DsSegmentedControl<T> extends StatelessWidget {
  const DsSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    this.onChanged,
    this.style = DsSegmentedStyle.pill,
    this.enabled = true,
  });
  final List<DsSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final DsSegmentedStyle style;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    final values = [for (final item in segments) item.value];
    return _control(
      enabled: active,
      label: active ? null : segments.map((item) => item.label).join(', '),
      disabledValue: active
          ? null
          : segments.where((item) => item.value == value).firstOrNull?.label,
      previous: _move(values, value, onChanged, -1),
      next: _move(values, value, onChanged, 1),
      child: DsTierScope.of(context).renderers.segmentedControl.build<T>(
        context,
        DsSegmentedControlProps<T>(
          segments: segments,
          value: value,
          onChanged: active ? onChanged : null,
          style: style,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsSegmentedControlProps<T> {
  const DsSegmentedControlProps({
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.style,
    required this.enabled,
  });
  final List<DsSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final DsSegmentedStyle style;
  final bool enabled;
}

abstract interface class DsSegmentedControlRenderer {
  Widget build<T>(BuildContext context, DsSegmentedControlProps<T> props);
}

class DsTabs extends StatelessWidget {
  const DsTabs({
    super.key,
    required this.tabs,
    required this.selectedId,
    this.onSelected,
    this.style = DsTabsStyle.underline,
    this.enabled = true,
  });
  final List<DsTabItem> tabs;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final DsTabsStyle style;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onSelected != null;
    final values = [for (final item in tabs) item.id];
    return _control(
      enabled: active,
      label: active ? null : tabs.map((item) => item.label).join(', '),
      disabledValue: active
          ? null
          : tabs.where((item) => item.id == selectedId).firstOrNull?.label,
      previous: _move(values, selectedId, onSelected, -1),
      next: _move(values, selectedId, onSelected, 1),
      child: DsTierScope.of(context).renderers.tabs.build(
        context,
        DsTabsProps(
          tabs: tabs,
          selectedId: selectedId,
          onSelected: active ? onSelected : null,
          style: style,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsTabsProps {
  const DsTabsProps({
    required this.tabs,
    required this.selectedId,
    required this.onSelected,
    required this.style,
    required this.enabled,
  });
  final List<DsTabItem> tabs;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final DsTabsStyle style;
  final bool enabled;
}

abstract interface class DsTabsRenderer {
  Widget build(BuildContext context, DsTabsProps props);
}

class DsAccordion extends StatelessWidget {
  const DsAccordion({
    super.key,
    required this.items,
    this.initiallyExpanded = 0,
  });
  final List<DsAccordionItem> items;
  final int? initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.accordion.build(
      context,
      DsAccordionProps(items: items, initiallyExpanded: initiallyExpanded),
    );
  }
}

@immutable
class DsAccordionProps {
  const DsAccordionProps({
    required this.items,
    required this.initiallyExpanded,
  });
  final List<DsAccordionItem> items;
  final int? initiallyExpanded;
}

abstract interface class DsAccordionRenderer {
  Widget build(BuildContext context, DsAccordionProps props);
}

class DsBreadcrumbs extends StatelessWidget {
  const DsBreadcrumbs({super.key, required this.items});
  final List<DsBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(
      context,
    ).renderers.breadcrumbs.build(context, DsBreadcrumbsProps(items: items));
  }
}

@immutable
class DsBreadcrumbsProps {
  const DsBreadcrumbsProps({required this.items});
  final List<DsBreadcrumbItem> items;
}

abstract interface class DsBreadcrumbsRenderer {
  Widget build(BuildContext context, DsBreadcrumbsProps props);
}

class DsTable extends StatelessWidget {
  const DsTable({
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
    this.loadingLabel = 'Loading rows',
  });
  final List<DsTableColumn> columns;
  final List<List<Widget>> rows;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int column, bool ascending)? onSort;
  final DsTableStatus status;
  final String emptyLabel;
  final int? page;
  final int? pageCount;
  final int? totalCount;
  final ValueChanged<int>? onPageChanged;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    return DsTierScope.of(context).renderers.table.build(
      context,
      DsTableProps(
        columns: columns,
        rows: rows,
        sortColumnIndex: sortColumnIndex,
        sortAscending: sortAscending,
        onSort: status == DsTableStatus.ready ? onSort : null,
        status: status,
        emptyLabel: emptyLabel,
        page: page,
        pageCount: pageCount,
        totalCount: totalCount,
        onPageChanged: status == DsTableStatus.ready ? onPageChanged : null,
        loadingLabel: loadingLabel,
      ),
    );
  }
}

@immutable
class DsTableProps {
  const DsTableProps({
    required this.columns,
    required this.rows,
    required this.sortColumnIndex,
    required this.sortAscending,
    required this.onSort,
    required this.status,
    required this.emptyLabel,
    required this.page,
    required this.pageCount,
    required this.totalCount,
    required this.onPageChanged,
    required this.loadingLabel,
  });
  final List<DsTableColumn> columns;
  final List<List<Widget>> rows;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int column, bool ascending)? onSort;
  final DsTableStatus status;
  final String emptyLabel;
  final int? page;
  final int? pageCount;
  final int? totalCount;
  final ValueChanged<int>? onPageChanged;
  final String loadingLabel;
}

abstract interface class DsTableRenderer {
  Widget build(BuildContext context, DsTableProps props);
}
