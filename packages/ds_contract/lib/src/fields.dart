part of '../ds_contract.dart';

class DsTextField extends StatelessWidget {
  const DsTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.onSubmitted,
    this.onChanged,
    this.suffix,
    this.prefixIcon,
    this.autofillHints,
    this.enabled = true,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.textInputAction,
    this.style = DsFieldStyle.outlined,
    this.variant = DsFieldVariant.outline,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final Widget? prefixIcon;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool readOnly;
  final int? minLines;
  final int? maxLines;
  final TextInputAction? textInputAction;
  final DsFieldStyle style;
  final DsFieldVariant variant;

  @override
  Widget build(BuildContext context) {
    return _FieldEditor(field: this);
  }

  Widget _buildEditor(
    BuildContext context,
    TextEditingController source,
    Key key,
  ) {
    final field = DsTierScope.of(context).renderers.textField.build(
      context,
      DsTextFieldProps(
        label: label,
        controller: source,
        hint: hint,
        helper: helper,
        errorText: errorText,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onSubmitted: enabled && !readOnly ? onSubmitted : null,
        onChanged: enabled && !readOnly ? onChanged : null,
        suffix: suffix,
        prefixIcon: prefixIcon,
        autofillHints: autofillHints,
        enabled: enabled,
        readOnly: readOnly,
        minLines: minLines,
        maxLines: maxLines,
        textInputAction: textInputAction,
        style: style,
        variant: variant,
      ),
    );
    Widget wrap(String? value) => _control(
      enabled: enabled,
      label: label,
      readOnly: readOnly,
      disabledValue: value,
      hint: errorText,
      child: KeyedSubtree(key: key, child: field),
    );

    if (enabled || obscureText) return wrap(null);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: source,
      builder: (context, value, child) => wrap(value.text),
    );
  }
}

class _FieldEditor extends StatefulWidget {
  const _FieldEditor({required this.field});

  final DsTextField field;

  @override
  State<_FieldEditor> createState() => _FieldEditorState();
}

class _FieldEditorState extends State<_FieldEditor> {
  // Reparent the same renderer when focus, pointer and touch guards change.
  final _editorKey = GlobalKey();
  TextEditingController? _local;

  @override
  void didUpdateWidget(_FieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.field.controller;
    if (previous != null && widget.field.controller == null) {
      _local = TextEditingController.fromValue(previous.value);
    } else if (widget.field.controller != null) {
      _local?.dispose();
      _local = null;
    }
  }

  @override
  void dispose() {
    _local?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source =
        widget.field.controller ?? (_local ??= TextEditingController());
    return widget.field._buildEditor(context, source, _editorKey);
  }
}

@immutable
class DsTextFieldProps {
  const DsTextFieldProps({
    required this.label,
    required this.controller,
    required this.hint,
    required this.helper,
    required this.errorText,
    required this.obscureText,
    required this.keyboardType,
    required this.onSubmitted,
    required this.onChanged,
    required this.suffix,
    required this.prefixIcon,
    required this.autofillHints,
    required this.enabled,
    required this.readOnly,
    required this.minLines,
    required this.maxLines,
    required this.textInputAction,
    required this.style,
    required this.variant,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final Widget? prefixIcon;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool readOnly;
  final int? minLines;
  final int? maxLines;
  final TextInputAction? textInputAction;
  final DsFieldStyle style;
  final DsFieldVariant variant;
}

abstract interface class DsTextFieldRenderer {
  Widget build(BuildContext context, DsTextFieldProps props);
}

class DsCheckbox extends StatelessWidget {
  const DsCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.tristate = false,
    this.enabled = true,
  });
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final bool tristate;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    return _control(
      enabled: active,
      label: label,
      checked: value ?? false,
      mixed: tristate && value == null,
      activate: () => onChanged!(
        value == true ? (tristate ? null : false) : value == false,
      ),
      child: DsTierScope.of(context).renderers.checkbox.build(
        context,
        DsCheckboxProps(
          value: value,
          onChanged: active ? onChanged : null,
          label: label,
          tristate: tristate,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsCheckboxProps {
  const DsCheckboxProps({
    required this.value,
    required this.onChanged,
    required this.label,
    required this.tristate,
    required this.enabled,
  });
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final bool tristate;
  final bool enabled;
}

abstract interface class DsCheckboxRenderer {
  Widget build(BuildContext context, DsCheckboxProps props);
}

class DsRadio<T> extends StatelessWidget {
  const DsRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.label,
    this.enabled = true,
  });
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    return _control(
      enabled: active,
      label: label,
      checked: value == groupValue,
      activate: () => onChanged!(value),
      child: DsTierScope.of(context).renderers.radio.build<T>(
        context,
        DsRadioProps<T>(
          value: value,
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
class DsRadioProps<T> {
  const DsRadioProps({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.label,
    required this.enabled,
  });
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final bool enabled;
}

abstract interface class DsRadioRenderer {
  Widget build<T>(BuildContext context, DsRadioProps<T> props);
}

class DsSwitch extends StatelessWidget {
  const DsSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.enabled = true,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    return _control(
      enabled: active,
      label: label,
      toggled: value,
      activate: () => onChanged!(!value),
      child: DsTierScope.of(context).renderers.switchControl.build(
        context,
        DsSwitchProps(
          value: value,
          onChanged: active ? onChanged : null,
          label: label,
          enabled: active,
        ),
      ),
    );
  }
}

@immutable
class DsSwitchProps {
  const DsSwitchProps({
    required this.value,
    required this.onChanged,
    required this.label,
    required this.enabled,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool enabled;
}

abstract interface class DsSwitchRenderer {
  Widget build(BuildContext context, DsSwitchProps props);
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
    this.style = DsFieldStyle.outlined,
    this.helper,
    this.errorText,
  });
  final String label;
  final List<DsSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String hint;
  final bool enabled;
  final DsFieldStyle style;
  final String? helper;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    return _control(
      enabled: active,
      label: label,
      hint: errorText,
      disabledValue: active
          ? null
          : items.where((item) => item.value == value).firstOrNull?.label,
      child: DsTierScope.of(context).renderers.select.build<T>(
        context,
        DsSelectProps<T>(
          label: label,
          items: items,
          value: value,
          onChanged: active ? onChanged : null,
          hint: hint,
          enabled: active,
          style: style,
          helper: helper,
          errorText: errorText,
        ),
      ),
    );
  }
}

@immutable
class DsSelectProps<T> {
  const DsSelectProps({
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.hint,
    required this.enabled,
    required this.style,
    required this.helper,
    required this.errorText,
  });
  final String label;
  final List<DsSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String hint;
  final bool enabled;
  final DsFieldStyle style;
  final String? helper;
  final String? errorText;
}

abstract interface class DsSelectRenderer {
  Widget build<T>(BuildContext context, DsSelectProps<T> props);
}

class DsDateTimePicker extends StatelessWidget {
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
  final bool enabled;
  final Locale? locale;
  final String? previousMonthTooltip;
  final String? nextMonthTooltip;
  final String? selectTimeLabel;
  final String Function(String formattedDate)? selectedLabelBuilder;
  final String Function(String formattedDate)? rangeStartLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final material = _materialLabels(context);
    final labels = material ?? const DefaultMaterialLocalizations();
    final timeLabel =
        selectTimeLabel ?? material?.timePickerDialHelpText ?? 'Select Time';
    final range = initialRange;
    final time = initialTime;
    final date = initialDate;
    final interactive = switch (mode) {
      DsDateTimeMode.date => onDateChanged != null,
      DsDateTimeMode.time => onTimeChanged != null,
      DsDateTimeMode.range => onRangeChanged != null,
    };
    return _control(
      enabled: enabled,
      interactive: interactive,
      label: switch (mode) {
        DsDateTimeMode.date => labels.datePickerHelpText,
        DsDateTimeMode.time => timeLabel,
        DsDateTimeMode.range => labels.dateRangePickerHelpText,
      },
      disabledValue: enabled
          ? null
          : switch (mode) {
              DsDateTimeMode.date =>
                date == null ? null : labels.formatFullDate(date),
              DsDateTimeMode.time =>
                time == null
                    ? null
                    : labels.formatTimeOfDay(
                        time,
                        alwaysUse24HourFormat:
                            MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
                            false,
                      ),
              DsDateTimeMode.range =>
                range == null
                    ? null
                    : '${labels.formatFullDate(range.start)} – ${labels.formatFullDate(range.end)}',
            },
      child: DsTierScope.of(context).renderers.dateTimePicker.build(
        context,
        DsDateTimePickerProps(
          mode: mode,
          initialDate: initialDate,
          initialRange: initialRange,
          initialTime: initialTime,
          onDateChanged: enabled ? onDateChanged : null,
          onRangeChanged: enabled ? onRangeChanged : null,
          onTimeChanged: enabled ? onTimeChanged : null,
          enabled: enabled,
          locale:
              locale ??
              DsLocaleScope.maybeOf(context) ??
              Localizations.maybeLocaleOf(context) ??
              WidgetsBinding.instance.platformDispatcher.locales.firstOrNull ??
              const Locale('en', 'US'),
          previousMonthTooltip:
              previousMonthTooltip ??
              material?.previousMonthTooltip ??
              'Previous month',
          nextMonthTooltip:
              nextMonthTooltip ?? material?.nextMonthTooltip ?? 'Next month',
          selectTimeLabel: timeLabel,
          selectedLabelBuilder:
              selectedLabelBuilder ?? (date) => 'Selected: $date',
          rangeStartLabelBuilder:
              rangeStartLabelBuilder ?? (date) => 'From $date (pick end)',
        ),
      ),
    );
  }
}

@immutable
class DsDateTimePickerProps {
  const DsDateTimePickerProps({
    required this.mode,
    required this.initialDate,
    required this.initialRange,
    required this.initialTime,
    required this.onDateChanged,
    required this.onRangeChanged,
    required this.onTimeChanged,
    required this.enabled,
    required this.locale,
    required this.previousMonthTooltip,
    required this.nextMonthTooltip,
    required this.selectTimeLabel,
    required this.selectedLabelBuilder,
    required this.rangeStartLabelBuilder,
  });
  final DsDateTimeMode mode;
  final DateTime? initialDate;
  final DsDateTimeRange? initialRange;
  final TimeOfDay? initialTime;
  final ValueChanged<DateTime>? onDateChanged;
  final ValueChanged<DsDateTimeRange>? onRangeChanged;
  final ValueChanged<TimeOfDay>? onTimeChanged;
  final bool enabled;
  final Locale locale;
  final String previousMonthTooltip;
  final String nextMonthTooltip;
  final String selectTimeLabel;
  final String Function(String formattedDate) selectedLabelBuilder;
  final String Function(String formattedDate) rangeStartLabelBuilder;
}

abstract interface class DsDateTimePickerRenderer {
  Widget build(BuildContext context, DsDateTimePickerProps props);
}
