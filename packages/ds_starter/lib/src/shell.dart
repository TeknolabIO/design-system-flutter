import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';

import 'navigation.dart';

/// Responsive admin shell for web, desktop and mobile.
///
/// Compact widths use a bottom navigation bar, medium widths use a rail, and
/// expanded widths use a side navigation. The selected section can expose
/// sub-options and section-specific actions.
class DsAdminShell extends StatelessWidget {
  const DsAdminShell({
    super.key,
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionSelected,
    required this.body,
    this.selectedOptionId,
    this.onOptionSelected,
    this.title,
    this.actions = const [],
    this.userLabel,
    this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout,
    this.sideNavStyleMode,
    this.onSideNavStyleModeChanged,
    this.sideNavWidth,
    this.onSideNavWidthChanged,
    this.sideNavHidden,
    this.onSideNavHiddenChanged,
    this.sideNavResizable = true,
    this.sideNavHideable = true,
  });

  final List<DsNavSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;
  final Widget body;
  final String? title;
  final List<Widget> actions;
  final String? userLabel;

  /// Group behavior in the large-icon rail style of the side menu.
  final DsRailSubmenuBehavior railSubmenuBehavior;

  /// Controlled side menu style mode. When null, medium widths start in the
  /// rail style and expanded widths start in auto mode.
  final DsSideNavStyleMode? sideNavStyleMode;
  final ValueChanged<DsSideNavStyleMode>? onSideNavStyleModeChanged;
  final double? sideNavWidth;
  final ValueChanged<double>? onSideNavWidthChanged;
  final bool? sideNavHidden;
  final ValueChanged<bool>? onSideNavHiddenChanged;
  final bool sideNavResizable;
  final bool sideNavHideable;

  static String optionNavId(String sectionId, String optionId) => 'option:$sectionId:$optionId';

  List<DsNavItem> get _navItems => [
        for (final section in sections)
          DsNavItem(
            id: section.id,
            label: section.label,
            icon: section.icon,
            selectParentOnTap: section.options.isNotEmpty,
            children: [
              for (final option in section.options)
                DsNavItem(
                  id: optionNavId(section.id, option.id),
                  label: option.label,
                  icon: option.icon,
                ),
            ],
          ),
      ];

  String get _selectedNavId {
    final section = _selected;
    final option = selectedOptionId;
    if (option != null && section.options.any((item) => item.id == option)) {
      return optionNavId(section.id, option);
    }
    return selectedSectionId;
  }

  void _onNavSelected(String id) {
    if (id.startsWith('option:')) {
      final rest = id.substring('option:'.length);
      final split = rest.indexOf(':');
      if (split < 0) return;
      final sectionId = rest.substring(0, split);
      final optionId = rest.substring(split + 1);
      if (sectionId != selectedSectionId) onSectionSelected(sectionId);
      onOptionSelected?.call(optionId);
      return;
    }
    onSectionSelected(id);
  }

  Widget _panel(BuildContext context, {required bool rail, required double expandedWidth}) {
    return DsSideNavPanel(
      items: _navItems,
      selectedId: _selectedNavId,
      onSelected: _onNavSelected,
      railSubmenuBehavior: railSubmenuBehavior,
      styleMode: sideNavStyleMode,
      initialStyleMode: rail ? DsSideNavStyleMode.rail : DsSideNavStyleMode.auto,
      onStyleModeChanged: onSideNavStyleModeChanged,
      width: sideNavWidth,
      initialWidth: rail ? 88 : expandedWidth,
      onWidthChanged: onSideNavWidthChanged,
      hidden: sideNavHidden,
      onHiddenChanged: onSideNavHiddenChanged,
      resizable: sideNavResizable,
      hideable: sideNavHideable,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: title ?? _selected.label,
            section: _selected,
            selectedOptionId: selectedOptionId,
            onOptionSelected: onOptionSelected,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  DsNavSection get _selected {
    return sections.firstWhere(
      (section) => section.id == selectedSectionId,
      orElse: () => sections.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final width = MediaQuery.sizeOf(context).width;
    final windowClass = brand.breakpoints.classify(width);
    final section = _selected;
    final pageTitle = title ?? section.label;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: pageTitle,
          section: section,
          selectedOptionId: selectedOptionId,
          onOptionSelected: onOptionSelected,
        ),
        Expanded(child: body),
      ],
    );

    final topBar = AppBar(
      title: Text(brand.brandName),
      actions: [
        ...actions,
        if (userLabel != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: brand.spacing.md),
            child: Center(child: Text(userLabel!)),
          ),
      ],
    );

    switch (windowClass) {
      case DsWindowClass.compact:
        return Scaffold(
          appBar: topBar,
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _indexOf(selectedSectionId),
            onDestinationSelected: (index) => onSectionSelected(sections[index].id),
            destinations: [
              for (final item in sections)
                NavigationDestination(icon: Icon(item.icon), label: item.label),
            ],
          ),
        );
      case DsWindowClass.medium:
        return Scaffold(
          appBar: topBar,
          body: _panel(context, rail: true, expandedWidth: 240),
        );
      case DsWindowClass.expanded:
        return Scaffold(
          appBar: topBar,
          body: _panel(context, rail: false, expandedWidth: 240),
        );
      case DsWindowClass.large:
        return Scaffold(
          appBar: topBar,
          body: _panel(context, rail: false, expandedWidth: 280),
        );
    }
  }

  int _indexOf(String id) {
    final index = sections.indexWhere((section) => section.id == id);
    return index < 0 ? 0 : index;
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.section,
    required this.selectedOptionId,
    required this.onOptionSelected,
  });

  final String title;
  final DsNavSection section;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        brand.spacing.lg,
        brand.spacing.md,
        brand.spacing.lg,
        brand.spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
              ),
              for (final action in section.actions)
                Padding(
                  padding: EdgeInsets.only(left: brand.spacing.sm),
                  child: action.icon == null
                      ? TextButton(
                          onPressed: action.onPressed,
                          child: Text(action.label),
                        )
                      : TextButton.icon(
                          onPressed: action.onPressed,
                          icon: Icon(action.icon),
                          label: Text(action.label),
                        ),
                ),
            ],
          ),
          if (section.options.isNotEmpty) ...[
            SizedBox(height: brand.spacing.sm),
            Wrap(
              spacing: brand.spacing.sm,
              children: [
                for (final option in section.options)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: option.id == selectedOptionId,
                    onSelected: (_) => onOptionSelected?.call(option.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
