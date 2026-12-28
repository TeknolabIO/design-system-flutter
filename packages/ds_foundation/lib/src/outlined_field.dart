import 'package:flutter/material.dart';

/// Field style of catalog inputs that can sit next to [DsTextField]-style fields.
enum DsFieldStyle {
  /// Label above the control. Current DsSelect look.
  labelAbove,

  /// Outlined control with the label sitting in the top border, matching
  /// DsTextField so fields and selects align in a grid.
  outlined,
}

/// Decoration shared by DsTextField and the outlined DsSelect.
///
/// It intentionally sets only what DsTextField set, so the ambient
/// [InputDecorationTheme] supplies the outline, fill, padding and typography
/// and both controls render identically.
InputDecoration dsOutlinedFieldDecoration(
  BuildContext context, {
  required String label,
  required bool enabled,
  String? hint,
  String? helper,
  String? errorText,
  Widget? suffixIcon,
}) {
  final muted = Theme.of(context).disabledColor;
  return InputDecoration(
    enabled: enabled,
    labelText: label,
    hintText: hint,
    helperText: helper,
    errorText: errorText,
    suffixIcon: suffixIcon,
    labelStyle: enabled ? null : TextStyle(color: muted),
    filled: enabled ? null : true,
    fillColor: enabled ? null : muted.withValues(alpha: 0.06),
  );
}
