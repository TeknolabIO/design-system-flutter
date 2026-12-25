import 'package:flutter/material.dart';

/// Action that belongs to one section, shown in the section header.
@immutable
class DsSectionAction {
  const DsSectionAction({
    required this.id,
    required this.label,
    this.icon,
    this.onPressed,
  });

  final String id;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
}

/// Sub-option inside a section, such as a filter, tab or nested page.
@immutable
class DsSectionOption {
  const DsSectionOption({
    required this.id,
    required this.label,
    this.icon,
  });

  final String id;
  final String label;
  final IconData? icon;
}

/// Top-level admin section with its own sub-options and actions.
@immutable
class DsNavSection {
  const DsNavSection({
    required this.id,
    required this.label,
    required this.icon,
    this.options = const [],
    this.actions = const [],
  });

  final String id;
  final String label;
  final IconData icon;
  final List<DsSectionOption> options;
  final List<DsSectionAction> actions;
}
