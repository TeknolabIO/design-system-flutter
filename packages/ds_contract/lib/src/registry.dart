part of '../ds_contract.dart';

/// Each adapter supplies the complete set of tier-rendered components.
abstract interface class DsRendererRegistry {
  DsButtonRenderer get button;
  DsIconButtonRenderer get iconButton;
  DsFabRenderer get fab;
  DsChipRenderer get chip;
  DsDisclosureRowRenderer get disclosureRow;
  DsMenuRenderer get menu;
  DsTextFieldRenderer get textField;
  DsCheckboxRenderer get checkbox;
  DsRadioRenderer get radio;
  DsSwitchRenderer get switchControl;
  DsSelectRenderer get select;
  DsDateTimePickerRenderer get dateTimePicker;
  DsLabelRenderer get label;
  DsBadgeRenderer get badge;
  DsAvatarRenderer get avatar;
  DsTooltipRenderer get tooltip;
  DsDividerRenderer get divider;
  DsSpinnerRenderer get spinner;
  DsProgressBarRenderer get progressBar;
  DsCardRenderer get card;
  DsAlertRenderer get alert;
  DsRadioGroupRenderer get radioGroup;
  DsSegmentedControlRenderer get segmentedControl;
  DsTabsRenderer get tabs;
  DsAccordionRenderer get accordion;
  DsBreadcrumbsRenderer get breadcrumbs;
  DsTableRenderer get table;
  DsToastRenderer get toast;
  DsModalRenderer get modal;
  DsConfirmDialogRenderer get confirmDialog;
}
