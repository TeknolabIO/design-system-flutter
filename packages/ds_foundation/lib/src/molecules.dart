import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'atoms.dart';
import 'locale.dart';
import 'look.dart';
import 'outlined_field.dart';

enum DsFieldVariant { outline, filled, underline }

/// Text field with tier border, focus ring and visual variant.
///
/// Single-line by default. Set [maxLines] above 1 (or to null for unlimited
/// growth) to get a multiline field with a multiline keyboard and the newline
/// input action. [readOnly] keeps the normal look but blocks edits while the
/// text stays selectable and copyable. [enabled] false shows a muted,
/// non-focusable field.
class DsCatalogTextField extends StatefulWidget {
  const DsCatalogTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.variant = DsFieldVariant.outline,
    this.obscureText = false,
    this.onChanged,
    this.prefixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final DsFieldVariant variant;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;

  /// When false, the field is muted, cannot be focused and ignores input.
  final bool enabled;

  /// When true, the field keeps its normal look and focus but cannot be edited.
  /// The text can still be selected and copied.
  final bool readOnly;

  /// Minimum visible lines for a multiline field.
  final int? minLines;

  /// Maximum visible lines. Defaults to 1 (single line). Null lets the field
  /// grow with its content.
  final int? maxLines;

  /// Keyboard type. Defaults to multiline when the field is multiline,
  /// otherwise text.
  final TextInputType? keyboardType;

  /// Input action. Defaults to newline when the field is multiline.
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<DsCatalogTextField> createState() => _DsCatalogTextFieldState();
}

class _DsCatalogTextFieldState extends State<DsCatalogTextField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final enabled = widget.enabled;
    final focused = enabled && _focus.hasFocus;
    final error = widget.errorText != null;
    final multiline = !widget.obscureText &&
        (widget.maxLines == null || widget.maxLines! > 1 || (widget.minLines ?? 1) > 1);
    final borderColor = error
        ? paint.colors.danger
        : focused
            ? paint.colors.focus
            : paint.colors.border;
    final radius = widget.variant == DsFieldVariant.underline
        ? BorderRadius.zero
        : paint.controlShape;
    final baseFill = widget.variant == DsFieldVariant.filled ? paint.colors.canvas : paint.colors.surface;
    final fill = enabled ? baseFill : Color.alphaBlend(paint.colors.muted.withValues(alpha: 0.08), baseFill);
    final ink = enabled ? paint.colors.ink : paint.colors.muted.withValues(alpha: 0.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DsLabel(text: widget.label, disabled: !enabled),
        SizedBox(height: paint.brand.spacing.xs),
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: widget.variant == DsFieldVariant.underline
                ? Border(bottom: BorderSide(color: borderColor, width: focused ? paint.focusWidth : paint.borderWidth))
                : Border.all(color: borderColor, width: focused ? paint.focusWidth : paint.borderWidth),
            boxShadow: focused && !paint.colors.isHighContrast
                ? [BoxShadow(color: paint.colors.focus.withValues(alpha: 0.22), blurRadius: 0, spreadRadius: 3)]
                : null,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: enabled,
            readOnly: widget.readOnly,
            obscureText: widget.obscureText,
            minLines: widget.obscureText ? null : widget.minLines,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            keyboardType: widget.keyboardType ?? (multiline ? TextInputType.multiline : null),
            textInputAction: widget.textInputAction ?? (multiline ? TextInputAction.newline : null),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            mouseCursor: enabled ? null : SystemMouseCursors.forbidden,
            style: TextStyle(color: ink),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(color: paint.colors.muted),
              prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon, color: paint.colors.muted),
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.symmetric(
                horizontal: paint.brand.spacing.md,
                vertical: paint.brand.spacing.sm,
              ),
            ),
          ),
        ),
        if (widget.errorText != null || widget.helper != null) ...[
          SizedBox(height: paint.brand.spacing.xs),
          Text(
            widget.errorText ?? widget.helper!,
            style: TextStyle(color: error ? paint.colors.danger : paint.colors.muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

@immutable
class DsSelectItem<T> {
  const DsSelectItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class DsSelect<T> extends StatelessWidget {
  const DsSelect({
    super.key,
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
    this.hint = 'Select',
    this.enabled = true,
    this.style = DsFieldStyle.labelAbove,
    this.helper,
    this.errorText,
  });

  final String label;
  final List<DsSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String hint;

  /// When false, the select is muted and cannot be opened even if [onChanged] is set.
  final bool enabled;

  /// [DsFieldStyle.labelAbove] (default) keeps the label above the control.
  /// [DsFieldStyle.outlined] uses the DsTextField decoration: outlined, with
  /// the label in the top border, so the select aligns with DsTextField.
  final DsFieldStyle style;

  /// Helper text under the control. Used by [DsFieldStyle.outlined].
  final String? helper;

  /// Error text under the control. Used by [DsFieldStyle.outlined].
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final items0 = [
      for (final item in items)
        DropdownMenuItem<T>(
          value: item.value,
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: 16, color: paint.colors.muted),
                SizedBox(width: paint.brand.spacing.sm),
              ],
              Text(item.label),
            ],
          ),
        ),
    ];
    if (style == DsFieldStyle.outlined) {
      final muted = Theme.of(context).disabledColor;
      return DropdownButtonFormField<T>(
        initialValue: value,
        items: items0,
        onChanged: enabled ? onChanged : null,
        hint: Text(hint),
        isExpanded: true,
        dropdownColor: paint.colors.surface,
        style: enabled
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.titleMedium?.copyWith(color: muted),
        iconDisabledColor: muted,
        decoration: dsOutlinedFieldDecoration(
          context,
          label: label,
          enabled: enabled,
          helper: helper,
          errorText: errorText,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DsLabel(text: label, disabled: !enabled),
        SizedBox(height: paint.brand.spacing.xs),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item.value,
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      Icon(item.icon, size: 16, color: paint.colors.muted),
                      SizedBox(width: paint.brand.spacing.sm),
                    ],
                    Text(item.label),
                  ],
                ),
              ),
          ],
          onChanged: enabled ? onChanged : null,
          hint: Text(hint),
          dropdownColor: paint.colors.surface,
          style: TextStyle(color: enabled ? paint.colors.ink : paint.colors.muted.withValues(alpha: 0.7)),
          iconDisabledColor: paint.colors.muted.withValues(alpha: 0.6),
          decoration: InputDecoration(
            enabled: enabled,
            filled: true,
            fillColor: enabled
                ? paint.colors.surface
                : Color.alphaBlend(paint.colors.muted.withValues(alpha: 0.08), paint.colors.surface),
            contentPadding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.md, vertical: paint.brand.spacing.sm),
            enabledBorder: OutlineInputBorder(
              borderRadius: paint.controlShape,
              borderSide: BorderSide(color: paint.colors.border, width: paint.borderWidth),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: paint.controlShape,
              borderSide: BorderSide(color: paint.colors.focus, width: paint.focusWidth),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: paint.controlShape,
              borderSide: BorderSide(color: paint.colors.border, width: paint.borderWidth),
            ),
          ),
        ),
      ],
    );
  }
}

@immutable
class DsRadioOption<T> {
  const DsRadioOption({required this.value, required this.label});

  final T value;
  final String label;
}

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

  /// When false, every option is muted and ignores taps.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          DsLabel(text: label!, disabled: !enabled),
          SizedBox(height: paint.brand.spacing.xs),
        ],
        for (final option in options)
          DsRadio<T>(
            value: option.value,
            groupValue: groupValue,
            onChanged: onChanged,
            label: option.label,
            enabled: enabled,
          ),
      ],
    );
  }
}

enum DsSegmentedStyle { pill, underline }

@immutable
class DsSegment<T> {
  const DsSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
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

  /// When false, the control is muted and ignores taps.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final active = enabled && onChanged != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: style == DsSegmentedStyle.pill ? paint.colors.canvas : Colors.transparent,
        borderRadius: paint.controlShape,
        border: style == DsSegmentedStyle.pill
            ? Border.all(color: paint.colors.border, width: paint.borderWidth)
            : Border(bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final segment in segments)
            InkWell(
              onTap: !active ? null : () => onChanged!(segment.value),
              borderRadius: paint.controlShape,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: paint.brand.spacing.md, vertical: paint.brand.spacing.sm),
                decoration: BoxDecoration(
                  color: segment.value == value && style == DsSegmentedStyle.pill ? paint.colors.surface : Colors.transparent,
                  borderRadius: paint.controlShape,
                  border: segment.value == value && style == DsSegmentedStyle.underline
                      ? Border(bottom: BorderSide(color: paint.colors.primary, width: 2))
                      : null,
                ),
                child: Row(
                  children: [
                    if (segment.icon != null) ...[
                      Icon(segment.icon, size: 16, color: segment.value == value ? paint.colors.ink : paint.colors.muted),
                      SizedBox(width: paint.brand.spacing.xs),
                    ],
                    Text(
                      segment.label,
                      style: TextStyle(
                        color: segment.value == value ? paint.colors.ink : paint.colors.muted,
                        fontWeight: segment.value == value ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

class DsQuantityStepper extends StatelessWidget {
  const DsQuantityStepper({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.enabled = true,
    this.decreaseTooltip,
    this.increaseTooltip,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final int step;

  /// When false, both buttons are disabled and the value is muted.
  final bool enabled;

  /// Tooltip of the decrease button. Defaults to `Decrease`.
  final String? decreaseTooltip;

  /// Tooltip of the increase button. Defaults to `Increase`.
  final String? increaseTooltip;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: paint.controlShape,
        border: Border.all(color: paint.colors.border, width: paint.borderWidth),
        color: paint.colors.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DsIconButton(
            icon: Icons.remove,
            tooltip: decreaseTooltip ?? 'Decrease',
            onPressed: !enabled || onChanged == null || value <= min ? null : () => onChanged!(value - step),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: enabled ? paint.colors.ink : paint.colors.muted.withValues(alpha: 0.7),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          DsIconButton(
            icon: Icons.add,
            tooltip: increaseTooltip ?? 'Increase',
            onPressed: !enabled || onChanged == null || value >= max ? null : () => onChanged!(value + step),
          ),
        ],
      ),
    );
  }
}

enum DsTabsStyle { underline, pills }

@immutable
class DsTabItem {
  const DsTabItem({required this.id, required this.label, this.icon});

  final String id;
  final String label;
  final IconData? icon;
}

class DsTabs extends StatelessWidget {
  const DsTabs({
    super.key,
    required this.tabs,
    required this.selectedId,
    this.onSelected,
    this.style = DsTabsStyle.underline,
  });

  final List<DsTabItem> tabs;
  final String selectedId;
  final ValueChanged<String>? onSelected;
  final DsTabsStyle style;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final isUnderline = style == DsTabsStyle.underline;
    return Container(
      decoration: isUnderline
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: paint.colors.border, width: paint.borderWidth),
              ),
            )
          : null,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in tabs)
              Padding(
                padding: EdgeInsets.only(right: paint.brand.spacing.xs),
                child: InkWell(
                  onTap: onSelected == null ? null : () => onSelected!(tab.id),
                  borderRadius: isUnderline
                      ? const BorderRadius.vertical(top: Radius.circular(6))
                      : paint.controlShape,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: paint.brand.spacing.md,
                      vertical: paint.brand.spacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: !isUnderline && tab.id == selectedId
                          ? paint.colors.primary
                          : Colors.transparent,
                      borderRadius: isUnderline ? null : paint.controlShape,
                      border: isUnderline
                          ? Border(
                              bottom: BorderSide(
                                color: tab.id == selectedId
                                    ? paint.colors.primary
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            )
                          : null,
                    ),
                    child: Text(
                      tab.label,
                      style: TextStyle(
                        color: !isUnderline && tab.id == selectedId
                            ? paint.colors.onPrimary
                            : tab.id == selectedId
                                ? paint.colors.ink
                                : paint.colors.muted,
                        fontWeight: tab.id == selectedId ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DsFilterBar extends StatelessWidget {
  const DsFilterBar({
    super.key,
    this.searchHint = 'Search',
    this.onSearchChanged,
    this.filters = const [],
    this.selectedFilters = const {},
    this.onFilterToggled,
    this.onClear,
    this.actions = const [],
    this.clearLabel = 'Clear',
  });

  final String searchHint;
  final ValueChanged<String>? onSearchChanged;
  final List<String> filters;
  final Set<String> selectedFilters;
  final ValueChanged<String>? onFilterToggled;
  final VoidCallback? onClear;
  final List<Widget> actions;

  /// Label of the clear button. Defaults to `Clear`.
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Wrap(
      spacing: paint.brand.spacing.sm,
      runSpacing: paint.brand.spacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 240,
          child: TextField(
            onChanged: onSearchChanged,
            style: TextStyle(color: paint.colors.ink),
            decoration: InputDecoration(
              hintText: searchHint,
              prefixIcon: Icon(Icons.search, color: paint.colors.muted),
              isDense: true,
              filled: true,
              fillColor: paint.colors.surface,
              enabledBorder: OutlineInputBorder(
                borderRadius: paint.controlShape,
                borderSide: BorderSide(color: paint.colors.border, width: paint.borderWidth),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: paint.controlShape,
                borderSide: BorderSide(color: paint.colors.focus, width: paint.focusWidth),
              ),
            ),
          ),
        ),
        for (final filter in filters)
          DsChip(
            label: filter,
            kind: DsChipKind.filter,
            selected: selectedFilters.contains(filter),
            tone: DsTone.primary,
            onSelected: onFilterToggled == null ? null : (_) => onFilterToggled!(filter),
          ),
        if (onClear != null)
          DsCatalogButton(
            label: clearLabel,
            variant: DsCatalogButtonVariant.ghost,
            size: DsCatalogButtonSize.sm,
            onPressed: onClear,
          ),
        ...actions,
      ],
    );
  }
}

class DsPagination extends StatelessWidget {
  const DsPagination({
    super.key,
    required this.page,
    required this.pageCount,
    this.totalCount,
    this.onPageChanged,
    this.previousPageTooltip,
    this.nextPageTooltip,
  });

  final int page;
  final int pageCount;
  final int? totalCount;
  final ValueChanged<int>? onPageChanged;

  /// Tooltip of the previous-page button. Defaults to
  /// [MaterialLocalizations.previousPageTooltip].
  final String? previousPageTooltip;

  /// Tooltip of the next-page button. Defaults to
  /// [MaterialLocalizations.nextPageTooltip].
  final String? nextPageTooltip;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final material = dsMaterialLocalizations(context);
    final pages = <int>[];
    final start = (page - 2).clamp(1, pageCount < 1 ? 1 : pageCount);
    final end = (start + 4).clamp(1, pageCount < 1 ? 1 : pageCount);
    for (var i = start; i <= end; i++) {
      pages.add(i);
    }
    return Wrap(
      spacing: paint.brand.spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DsIconButton(
          icon: Icons.chevron_left,
          tooltip: previousPageTooltip ?? material?.previousPageTooltip ?? 'Previous page',
          variant: DsIconButtonVariant.outline,
          size: 36,
          onPressed: page > 1 && onPageChanged != null ? () => onPageChanged!(page - 1) : null,
        ),
        for (final item in pages)
          Material(
            color: item == page ? paint.colors.primary : paint.colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: paint.controlShape,
              side: BorderSide(
                color: item == page ? paint.colors.primary : paint.colors.border,
                width: paint.borderWidth,
              ),
            ),
            child: InkWell(
              onTap: onPageChanged == null ? null : () => onPageChanged!(item),
              borderRadius: paint.controlShape,
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Text(
                    '$item',
                    style: TextStyle(
                      color: item == page ? paint.colors.onPrimary : paint.colors.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        DsIconButton(
          icon: Icons.chevron_right,
          tooltip: nextPageTooltip ?? material?.nextPageTooltip ?? 'Next page',
          variant: DsIconButtonVariant.outline,
          size: 36,
          onPressed: page < pageCount && onPageChanged != null ? () => onPageChanged!(page + 1) : null,
        ),
        if (totalCount != null)
          Padding(
            padding: EdgeInsets.only(left: paint.brand.spacing.sm),
            child: Text('$totalCount total', style: TextStyle(color: paint.colors.muted)),
          ),
      ],
    );
  }
}

/// Where a [DsStepper] label sits relative to its step circle.
enum DsStepLabelPosition {
  /// Label centred above the circle, wrapping onto up to two lines.
  top,

  /// Label centred below the circle, wrapping onto up to two lines.
  bottom,

  /// Label to the left of the circle, mirroring [right].
  left,

  /// Label to the right of the circle. Current default.
  right,
}

class DsStepper extends StatelessWidget {
  const DsStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    this.labelPosition = DsStepLabelPosition.right,
  });

  final List<String> steps;
  final int currentIndex;

  /// Label placement. Defaults to [DsStepLabelPosition.right], the original
  /// layout with the label beside the circle.
  final DsStepLabelPosition labelPosition;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    if (labelPosition == DsStepLabelPosition.top ||
        labelPosition == DsStepLabelPosition.bottom) {
      return _verticalLabels(paint);
    }
    final labelOnLeft = labelPosition == DsStepLabelPosition.left;
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (labelOnLeft) ...[
            Flexible(child: _sideLabel(paint, i)),
            SizedBox(width: paint.brand.spacing.sm),
          ],
          _circle(paint, i),
          if (!labelOnLeft) ...[
            SizedBox(width: paint.brand.spacing.sm),
            Flexible(child: _sideLabel(paint, i)),
          ],
          if (i < steps.length - 1) _sideConnector(paint, i),
        ],
      ],
    );
  }

  Widget _circle(DsPaint paint, int i) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i <= currentIndex ? paint.colors.primary : paint.colors.surface,
        border: Border.all(
          color: i <= currentIndex ? paint.colors.primary : paint.colors.border,
          width: i == currentIndex ? paint.borderWidth + 0.5 : paint.borderWidth,
        ),
      ),
      child: i < currentIndex
          ? Icon(Icons.check, size: 15, color: paint.colors.onPrimary)
          : Text(
              '${i + 1}',
              style: TextStyle(
                color: i == currentIndex ? paint.colors.onPrimary : paint.colors.muted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
    );
  }

  TextStyle _labelStyle(DsPaint paint, int i) {
    return TextStyle(
      color: i <= currentIndex ? paint.colors.ink : paint.colors.muted,
      fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w500,
      fontSize: 13,
    );
  }

  Widget _sideLabel(DsPaint paint, int i) {
    return Text(
      steps[i],
      overflow: TextOverflow.ellipsis,
      style: _labelStyle(paint, i),
    );
  }

  Widget _sideConnector(DsPaint paint, int i) {
    return Expanded(
      child: Container(
        height: 2,
        margin: EdgeInsets.symmetric(horizontal: paint.brand.spacing.sm),
        decoration: BoxDecoration(
          color: i < currentIndex ? paint.colors.primary : paint.colors.border,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }

  Widget _verticalLabels(DsPaint paint) {
    final above = labelPosition == DsStepLabelPosition.top;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (above) ...[
                  _stackedLabel(paint, i),
                  SizedBox(height: paint.brand.spacing.sm),
                ],
                SizedBox(
                  height: 30,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: i == 0
                                ? const SizedBox.shrink()
                                : _line(paint, i - 1 < currentIndex),
                          ),
                          const SizedBox(width: 30),
                          Expanded(
                            child: i == steps.length - 1
                                ? const SizedBox.shrink()
                                : _line(paint, i < currentIndex),
                          ),
                        ],
                      ),
                      _circle(paint, i),
                    ],
                  ),
                ),
                if (!above) ...[
                  SizedBox(height: paint.brand.spacing.sm),
                  _stackedLabel(paint, i),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _line(DsPaint paint, bool done) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: done ? paint.colors.primary : paint.colors.border,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }

  Widget _stackedLabel(DsPaint paint, int i) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        steps[i],
        textAlign: TextAlign.center,
        maxLines: 2,
        softWrap: true,
        overflow: TextOverflow.clip,
        style: _labelStyle(paint, i),
      ),
    );
  }
}

@immutable
class DsAccordionItem {
  const DsAccordionItem({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;
}

class DsAccordion extends StatefulWidget {
  const DsAccordion({
    super.key,
    required this.items,
    this.initiallyExpanded = 0,
  });

  final List<DsAccordionItem> items;
  final int? initiallyExpanded;

  @override
  State<DsAccordion> createState() => _DsAccordionState();
}

class _DsAccordionState extends State<DsAccordion> {
  late int? _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Column(
      children: [
        for (var i = 0; i < widget.items.length; i++)
          Container(
            margin: EdgeInsets.only(bottom: paint.brand.spacing.sm),
            decoration: BoxDecoration(
              color: paint.colors.surface,
              borderRadius: paint.shape,
              border: Border.all(color: paint.colors.border, width: paint.borderWidth),
            ),
            child: Column(
              children: [
                DsDisclosureRow(
                  title: widget.items[i].title,
                  subtitle: widget.items[i].subtitle,
                  expanded: _open == i,
                  onToggle: () => setState(() => _open = _open == i ? null : i),
                ),
                if (_open == i)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      paint.brand.spacing.md,
                      0,
                      paint.brand.spacing.md,
                      paint.brand.spacing.md,
                    ),
                    child: Align(alignment: Alignment.centerLeft, child: widget.items[i].child),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class DsSurfaceCard extends StatelessWidget {
  const DsSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final content = Padding(
      padding: padding ?? EdgeInsets.all(paint.brand.spacing.md),
      child: child,
    );
    return Material(
      color: paint.colors.surface,
      elevation: paint.elevation,
      shape: RoundedRectangleBorder(
        borderRadius: paint.shape,
        side: BorderSide(color: paint.colors.border, width: paint.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

enum DsMetricLayout { compact, expanded }

class DsMetricCard extends StatelessWidget {
  const DsMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.tone = DsTone.primary,
    this.layout = DsMetricLayout.expanded,
    this.icon,
  });

  final String label;
  final String value;
  final String? delta;
  final DsTone tone;
  final DsMetricLayout layout;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final compact = layout == DsMetricLayout.compact;
    return DsSurfaceCard(
      padding: EdgeInsets.all(compact ? paint.brand.spacing.sm : paint.brand.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: TextStyle(color: paint.colors.muted))),
              if (icon != null) DsIconBadge(icon: icon!, tone: tone, size: compact ? 28 : 36),
            ],
          ),
          SizedBox(height: paint.brand.spacing.sm),
          Text(
            value,
            style: TextStyle(
              color: paint.colors.ink,
              fontSize: compact ? 20 : 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (delta != null) ...[
            SizedBox(height: paint.brand.spacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: paint.soft(tone),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                delta!,
                style: TextStyle(
                  color: paint.tone(tone),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DsModuleCard extends StatelessWidget {
  const DsModuleCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.widgets_outlined,
    this.status,
    this.statusTone = DsTone.neutral,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? status;
  final DsTone statusTone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsSurfaceCard(
      onTap: onAction,
      child: Row(
        children: [
          DsIconBadge(icon: icon, tone: DsTone.primary),
          SizedBox(width: paint.brand.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700)),
                if (subtitle != null) Text(subtitle!, style: TextStyle(color: paint.colors.muted)),
              ],
            ),
          ),
          if (status != null) DsStatusChip(label: status!, tone: statusTone),
          if (actionLabel != null) ...[
            SizedBox(width: paint.brand.spacing.sm),
            Text(actionLabel!, style: TextStyle(color: paint.colors.primary, fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }
}

void showDsToast(
  BuildContext context, {
  required String message,
  DsTone tone = DsTone.neutral,
  Duration duration = const Duration(seconds: 3),
}) {
  final overlay = Overlay.maybeOf(context);
  final paint = DsPaint.of(context);
  if (overlay == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));
    return;
  }
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      return Positioned(
        right: 16,
        bottom: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: paint.colors.surface,
              borderRadius: paint.shape,
              border: Border.all(color: paint.tone(tone), width: paint.borderWidth),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 18, color: paint.tone(tone)),
                const SizedBox(width: 8),
                Flexible(child: Text(message, style: TextStyle(color: paint.colors.ink))),
              ],
            ),
          ),
        ),
      );
    },
  );
  overlay.insert(entry);
  Future<void>.delayed(duration, () {
    if (entry.mounted) entry.remove();
  });
}

@immutable
class DsChartLegendItem {
  const DsChartLegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

class DsChartLegend extends StatelessWidget {
  const DsChartLegend({super.key, required this.items});

  final List<DsChartLegendItem> items;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Wrap(
      spacing: paint.brand.spacing.md,
      runSpacing: paint.brand.spacing.xs,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
              ),
              SizedBox(width: paint.brand.spacing.xs),
              Text(item.label, style: TextStyle(color: paint.colors.muted)),
            ],
          ),
      ],
    );
  }
}

/// Compact theme mode and contrast switcher.
class DsThemeToolbar extends StatelessWidget {
  const DsThemeToolbar({
    super.key,
    required this.themeMode,
    required this.contrastMode,
    this.onThemeModeChanged,
    this.onContrastModeChanged,
  });

  final DsThemeMode themeMode;
  final DsContrastMode contrastMode;
  final ValueChanged<DsThemeMode>? onThemeModeChanged;
  final ValueChanged<DsContrastMode>? onContrastModeChanged;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsSurfaceCard(
      padding: EdgeInsets.all(paint.brand.spacing.sm),
      child: Wrap(
        spacing: paint.brand.spacing.sm,
        runSpacing: paint.brand.spacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DsSegmentedControl<DsThemeMode>(
            value: themeMode,
            onChanged: onThemeModeChanged,
            segments: const [
              DsSegment(value: DsThemeMode.light, label: 'Light', icon: Icons.light_mode_outlined),
              DsSegment(value: DsThemeMode.dark, label: 'Dark', icon: Icons.dark_mode_outlined),
              DsSegment(value: DsThemeMode.system, label: 'System', icon: Icons.brightness_auto_outlined),
            ],
          ),
          DsSwitch(
            value: contrastMode == DsContrastMode.high,
            label: 'High contrast',
            onChanged: onContrastModeChanged == null
                ? null
                : (value) => onContrastModeChanged!(value ? DsContrastMode.high : DsContrastMode.normal),
          ),
        ],
      ),
    );
  }
}


/// Inline feedback banner for info, success, warning, and danger messages.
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

  /// Tooltip of the dismiss button. Defaults to
  /// [MaterialLocalizations.modalBarrierDismissLabel].
  final String? dismissTooltip;

  IconData _defaultIcon() {
    switch (tone) {
      case DsTone.success:
        return Icons.check_circle_outline;
      case DsTone.warning:
        return Icons.warning_amber_rounded;
      case DsTone.danger:
        return Icons.error_outline;
      case DsTone.info:
      case DsTone.primary:
      case DsTone.secondary:
      case DsTone.neutral:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final accent = tone == DsTone.neutral ? paint.colors.ink : paint.tone(tone);
    return Container(
      padding: EdgeInsets.all(paint.brand.spacing.md),
      decoration: BoxDecoration(
        color: tone == DsTone.neutral
            ? paint.colors.surface
            : accent.withValues(alpha: paint.colors.isDark ? 0.12 : 0.08),
        borderRadius: paint.shape,
        border: Border.all(
          color: tone == DsTone.neutral
              ? paint.colors.border
              : accent.withValues(alpha: paint.colors.isHighContrast ? 1.0 : 0.42),
          width: paint.borderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon ?? _defaultIcon(), size: 19, color: accent),
          ),
          SizedBox(width: paint.brand.spacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: paint.colors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    description!,
                    style: TextStyle(
                      color: paint.colors.muted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
                if (action != null) ...[
                  SizedBox(height: paint.brand.spacing.sm),
                  action!,
                ],
              ],
            ),
          ),
          if (onDismiss != null) ...[
            SizedBox(width: paint.brand.spacing.xs),
            DsIconButton(
              icon: Icons.close,
              tooltip: dismissTooltip ??
                  dsMaterialLocalizations(context)?.modalBarrierDismissLabel ??
                  'Dismiss',
              size: 28,
              iconSize: 16,
              onPressed: onDismiss,
            ),
          ],
        ],
      ),
    );
  }
}

@immutable
class DsBreadcrumbItem {
  const DsBreadcrumbItem({required this.label, this.onTap, this.icon});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
}

/// Hierarchical path navigation with subtle chevron separators.
class DsBreadcrumbs extends StatelessWidget {
  const DsBreadcrumbs({
    super.key,
    required this.items,
  });

  final List<DsBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Builder(
            builder: (context) {
              final item = items[i];
              final isLast = i == items.length - 1;
              final content = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icon != null) ...[
                    Icon(
                      item.icon,
                      size: 14,
                      color: isLast ? paint.colors.ink : paint.colors.muted,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    item.label,
                    style: TextStyle(
                      color: isLast ? paint.colors.ink : paint.colors.muted,
                      fontSize: 12.5,
                      fontWeight: isLast ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              );
              if (item.onTap == null || isLast) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  child: content,
                );
              }
              return InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: content,
                ),
              );
            },
          ),
          if (i < items.length - 1)
            Icon(
              Icons.chevron_right,
              size: 15,
              color: paint.colors.muted.withValues(alpha: 0.7),
            ),
        ],
      ],
    );
  }
}
