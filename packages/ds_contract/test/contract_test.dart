import 'package:ds_contract/ds_contract.dart';
import 'package:ds_tokens/ds_tokens.dart' show DsTokens;
import 'package:flutter/foundation.dart';
// Use the same SDK Material types as the contract on older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    show TimeOfDay, MaterialApp, Material, TextField, MaterialLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Tier implements DsTier {
  @override
  final id = DsTierId.starter;
  @override
  final _Registry renderers = _Registry();
  late DsAppConfig config;

  @override
  Widget buildApp(BuildContext context, DsAppConfig config) {
    expect(DsTierScope.of(context), same(this));
    this.config = config;
    return Directionality(textDirection: TextDirection.ltr, child: config.home);
  }

  Widget wrap(Widget child) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: DsTierScope(tier: this, child: child),
    ),
  );
}

class _Registry implements DsRendererRegistry {
  @override
  final _Button button = _Button();
  @override
  final _Field textField = _Field();
  @override
  final _Select select = _Select();
  @override
  final _Checkbox checkbox = _Checkbox();
  @override
  final _Chip chip = _Chip();
  @override
  final _DisclosureRow disclosureRow = _DisclosureRow();
  @override
  final _DateTimePicker dateTimePicker = _DateTimePicker();
  @override
  final _Alert alert = _Alert();
  @override
  final _Table table = _Table();
  @override
  final _Menu menu = _Menu();
  @override
  final _Modal modal = _Modal();
  @override
  final _Group radioGroup = _Group();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Button implements DsButtonRenderer {
  late DsButtonProps props;
  int attempts = 0;
  @override
  Widget build(BuildContext context, DsButtonProps props) {
    this.props = props;
    return Focus(
      autofocus: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          attempts++;
          props.onPressed?.call();
        },
        child: Text(props.label),
      ),
    );
  }
}

class _Field implements DsTextFieldRenderer {
  late DsTextFieldProps props;
  @override
  Widget build(BuildContext context, DsTextFieldProps props) {
    this.props = props;
    return TextField(
      controller: props.controller,
      obscureText: props.obscureText,
      enabled: props.enabled,
      readOnly: props.readOnly,
      onChanged: props.onChanged,
      onSubmitted: props.onSubmitted,
    );
  }
}

class _Select implements DsSelectRenderer {
  late DsSelectProps<Object?> props;
  @override
  Widget build<T>(BuildContext context, DsSelectProps<T> props) {
    this.props = props;
    return const SizedBox();
  }
}

class _Group implements DsRadioGroupRenderer {
  @override
  Widget build<T>(BuildContext context, DsRadioGroupProps<T> props) =>
      const Focus(autofocus: true, child: SizedBox());
}

class _Checkbox implements DsCheckboxRenderer {
  @override
  Widget build(BuildContext context, DsCheckboxProps props) =>
      const Focus(autofocus: true, child: SizedBox());
}

class _Chip implements DsChipRenderer {
  late DsChipProps props;
  @override
  Widget build(BuildContext context, DsChipProps props) {
    this.props = props;
    return const Text('Chip');
  }
}

class _DisclosureRow implements DsDisclosureRowRenderer {
  late DsDisclosureRowProps props;
  @override
  Widget build(BuildContext context, DsDisclosureRowProps props) {
    this.props = props;
    return const Text('DisclosureRow');
  }
}

class _DateTimePicker implements DsDateTimePickerRenderer {
  late DsDateTimePickerProps props;
  int attempts = 0;
  @override
  Widget build(BuildContext context, DsDateTimePickerProps props) {
    this.props = props;
    const content = Text('DateTimePicker');
    if (props.enabled) return content;
    // Even a renderer that leaves a gesture active must be guarded.
    return GestureDetector(onTap: () => attempts++, child: content);
  }
}

class _Alert implements DsAlertRenderer {
  late DsAlertProps props;
  @override
  Widget build(BuildContext context, DsAlertProps props) {
    this.props = props;
    return const Text('Alert');
  }
}

class _Table implements DsTableRenderer {
  late DsTableProps props;
  @override
  Widget build(BuildContext context, DsTableProps props) {
    this.props = props;
    return const Text('Table');
  }
}

class _Menu implements DsMenuRenderer {
  late DsMenuProps props;
  @override
  Widget build(BuildContext context, DsMenuProps props) {
    this.props = props;
    return const SizedBox();
  }
}

class _Modal implements DsModalRenderer {
  late DsModalProps props;
  @override
  Future<T?> show<T>(BuildContext context, DsModalProps props) async {
    this.props = props;
    return 42 as T;
  }
}

void main() {
  late _Tier tier;
  setUp(() => tier = _Tier());

  testWidgets('a missing scope points to DsApp', (tester) async {
    await tester.pumpWidget(const DsButton(label: 'Save'));
    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect(error.toString(), contains('Wrap your app in DsApp'));
  });

  testWidgets(
    'app installs scope before buildApp and forwards token themes and defaults',
    (tester) async {
      const brand = BrandConfig(brandName: 'Test');
      const home = DsButton(label: 'Home');
      await tester.pumpWidget(DsApp(tier: tier, brand: brand, home: home));
      expect(tier.config.home, same(home));
      expect(tier.config.lightTheme.extension<DsTokens>()!.brand, same(brand));
      expect(tier.config.darkTheme.extension<DsTokens>()!.brand, same(brand));
      expect(tier.config.density, DsDensity.comfortable);
      expect(tier.config.themeMode, DsThemeMode.system);
      expect(tier.config.contrastMode, DsContrastMode.normal);
      expect(tier.renderers.button.props.enabled, isFalse);
      await tester.pumpWidget(
        DsApp(
          tier: tier,
          brand: brand,
          home: home,
          title: 'Demo',
          themeMode: DsThemeMode.dark,
          contrastMode: DsContrastMode.high,
          density: DsDensity.compact,
        ),
      );
      expect(tier.config.title, 'Demo');
      expect(tier.config.density, DsDensity.compact);
      expect(tier.config.themeMode, DsThemeMode.dark);
      expect(tier.config.contrastMode, DsContrastMode.high);
    },
  );

  testWidgets('nearest scope can replace the tier for a constant child', (
    tester,
  ) async {
    final _Tier other = _Tier();
    Widget preview(_Tier inner) => tier.wrap(
      DsTierScope(
        tier: inner,
        child: const DsButton(label: 'Preview'),
      ),
    );
    await tester.pumpWidget(preview(other));
    expect(other.renderers.button.props.label, 'Preview');
    await tester.pumpWidget(preview(tier));
    expect(tier.renderers.button.props.label, 'Preview');
  });

  testWidgets('button resolves leading, defaults and keyboard activation', (
    tester,
  ) async {
    var calls = 0;
    const leading = SizedBox(width: 10);
    await tester.pumpWidget(
      tier.wrap(
        DsButton(
          label: 'Save',
          icon: const SizedBox(),
          leading: leading,
          onPressed: () => calls++,
        ),
      ),
    );
    await tester.pump();
    final props = tier.renderers.button.props;
    expect(props.enabled, isTrue);
    expect(props.variant, DsButtonVariant.primary);
    expect(props.size, DsSize.md);
    expect(props.leading, same(leading));
    expect(props.icon, isNull);
    await tester.tap(find.text('Save'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(calls, 3);
  });

  for (final loading in [false, true]) {
    testWidgets(
      'disabled button blocks even an unguarded renderer (loading=$loading)',
      (tester) async {
        await tester.pumpWidget(
          tier.wrap(
            DsButton(
              label: 'Save',
              enabled: loading,
              loading: loading,
              onPressed: () => fail('Activated'),
            ),
          ),
        );
        await tester.pump();
        final renderer = tier.renderers.button;
        expect(renderer.props.enabled, isFalse);
        expect(renderer.props.onPressed, isNull);
        await tester.tap(find.text('Save'), warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        expect(renderer.attempts, 0);
        expect(
          tester.getSemantics(find.byType(DsButton)),
          matchesSemantics(
            label: 'Save',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            value: loading ? 'Busy' : '',
            isLiveRegion: loading,
            textDirection: TextDirection.ltr,
          ),
        );
      },
    );
  }

  testWidgets('display components keep enabled semantics without tap actions', (
    tester,
  ) async {
    for (final widget in const <Widget>[
      DsChip(label: 'Ready'),
      DsDisclosureRow(title: 'Details', expanded: true),
      DsDateTimePicker(),
    ]) {
      await tester.pumpWidget(tier.wrap(widget));
      expect(
        tester.getSemantics(find.byWidget(widget)),
        isSemantics(
          hasEnabledState: true,
          isEnabled: true,
          isButton: false,
          hasTapAction: false,
        ),
      );
      expect(find.byType(AbsorbPointer), findsNothing);
      expect(find.byType(ExcludeFocus), findsNothing);
    }
    expect(tier.renderers.chip.props.enabled, isTrue);
    expect(tier.renderers.disclosureRow.props.enabled, isTrue);
    expect(tier.renderers.dateTimePicker.props.enabled, isTrue);
  });

  testWidgets('controller alone supports editing until explicitly disabled', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    Widget field(bool enabled) => MaterialApp(
      home: Material(
        child: tier.wrap(
          DsTextField(label: 'Name', controller: controller, enabled: enabled),
        ),
      ),
    );
    await tester.pumpWidget(field(true));
    expect(tier.renderers.textField.props.enabled, isTrue);
    await tester.enterText(find.byType(TextField), 'Ada');
    expect(controller.text, 'Ada');
    await tester.pumpWidget(field(false));
    expect(tier.renderers.textField.props.enabled, isFalse);
    expect(
      tester.getSemantics(find.byType(DsTextField)),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets(
    'disabled field follows controller handoffs without taking ownership',
    (tester) async {
      final external = TextEditingController(text: 'Ada');
      addTearDown(external.dispose);
      Future<void> show(
        TextEditingController? controller,
        String expected,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: tier.wrap(
                DsTextField(
                  label: 'Name',
                  controller: controller,
                  enabled: false,
                ),
              ),
            ),
          ),
        );
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          expected,
        );
        expect(tester.getSemantics(find.byType(DsTextField)).value, expected);
      }

      await show(null, '');
      await show(external, 'Ada');
      await show(null, 'Ada');
      external.text = 'Grace';
      await tester.pump();
      expect(tester.getSemantics(find.byType(DsTextField)).value, 'Ada');
      await show(external, 'Grace');
    },
  );

  testWidgets(
    'touch platforms expand hits without resizing the button or text',
    (tester) async {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      var calls = 0;
      Future<void> show(TargetPlatform platform) async {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(
          tier.wrap(DsButton(label: 'Go', onPressed: () => calls++)),
        );
      }

      await show(TargetPlatform.linux);
      final button = find.byType(DsButton);
      final size = tester.getSize(button);
      expect(size.width, lessThan(48));
      expect(size.height, lessThan(48));
      final center = tester.getCenter(button);
      await tester.tapAt(center + const Offset(23, 23));
      expect(calls, 0);
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        await show(platform);
        expect(tester.getSize(button), size);
        expect(tester.getSize(find.text('Go')), size);
        calls = 0;
        await tester.tapAt(center + const Offset(23, 23));
        await tester.tapAt(center - const Offset(23, 23));
        expect(calls, 2);
        await tester.tapAt(center + const Offset(25, 0));
        await tester.tapAt(center + const Offset(0, 25));
        expect(calls, 2);
      }
    },
  );

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final obscure in [false, true]) {
      testWidgets(
        'controller-free field survives disabling on $platform (obscure=$obscure)',
        (tester) async {
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          debugDefaultTargetPlatformOverride = platform;
          final changes = <String>[];
          Widget field(bool enabled) => MaterialApp(
            home: Material(
              child: tier.wrap(
                DsTextField(
                  label: 'Name',
                  enabled: enabled,
                  obscureText: obscure,
                  onChanged: changes.add,
                ),
              ),
            ),
          );
          await tester.pumpWidget(field(true));
          final editable = find.byType(EditableText);
          await tester.enterText(editable, 'Ada');
          final state = tester.state<EditableTextState>(editable);
          await tester.pumpWidget(field(false));
          await tester.pumpAndSettle();
          expect(tester.widget<EditableText>(editable).controller.text, 'Ada');
          expect(tester.state(editable), same(state));
          expect(
            tester.getSemantics(find.byType(DsTextField)),
            isSemantics(
              label: 'Name',
              value: obscure ? '' : 'Ada',
              isEnabled: false,
              hasTapAction: false,
              hasSetTextAction: false,
            ),
          );
          await tester.tapAt(tester.getCenter(editable));
          await tester.pump();
          expect(
            tester.widget<EditableText>(editable).focusNode.hasFocus,
            isFalse,
          );
          expect(changes, ['Ada']);
          await tester.pumpWidget(field(true));
          expect(tester.state(editable), same(state));
          expect(tester.widget<EditableText>(editable).controller.text, 'Ada');
          await tester.enterText(editable, 'Grace');
          expect(changes, ['Ada', 'Grace']);
        },
      );
    }

    testWidgets('painted backgrounds allow expanded hits on $platform', (
      tester,
    ) async {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      debugDefaultTargetPlatformOverride = platform;
      var calls = 0;
      await tester.pumpWidget(
        tier.wrap(
          Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox.square(
                dimension: 100,
                child: ColoredBox(color: Color(0xFFFFFFFF)),
              ),
              DsButton(label: 'A', onPressed: () => calls++),
            ],
          ),
        ),
      );
      final button = find.byType(DsButton);
      expect(tester.getSize(button), tester.getSize(find.text('A')));
      final center = tester.getCenter(button);
      for (final dx in [0.0, -23.0, 23.0]) {
        await tester.tapAt(center + Offset(dx, 0));
      }
      expect(calls, 3);
      await tester.tapAt(center + const Offset(25, 0));
      expect(calls, 3);
    });

    testWidgets('empty siblings allow expanded hits on $platform', (
      tester,
    ) async {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      debugDefaultTargetPlatformOverride = platform;
      var calls = 0;
      await tester.pumpWidget(
        tier.wrap(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(dimension: 60),
              DsButton(label: 'A', onPressed: () => calls++),
              const SizedBox.square(dimension: 60),
            ],
          ),
        ),
      );
      final center = tester.getCenter(find.text('A'));
      for (final dx in [0.0, -23.0, 23.0, 25.0]) {
        await tester.tapAt(center + Offset(dx, 0));
      }
      expect(calls, 3);
    });

    testWidgets(
      'expanded hits respect native and disabled controls on $platform',
      (tester) async {
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        debugDefaultTargetPlatformOverride = platform;
        final taps = <String>[];
        await tester.pumpWidget(
          tier.wrap(
            Row(
              children: [
                GestureDetector(
                  onTap: () => taps.add('A'),
                  child: const Text('A'),
                ),
                const DsButton(label: 'B'),
                DsButton(label: 'C', onPressed: () => taps.add('C')),
              ],
            ),
          ),
        );
        final a = tester.getRect(find.text('A'));
        final insideA = a.centerRight - const Offset(1, 0);
        expect(tester.getCenter(find.text('C')).dx - insideA.dx, lessThan(24));
        await tester.tapAt(insideA);
        await tester.tapAt(tester.getCenter(find.text('B')));
        expect(taps, ['A']);
      },
    );

    testWidgets('adjacent buttons prioritize actual bounds on $platform', (
      tester,
    ) async {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      debugDefaultTargetPlatformOverride = platform;
      final taps = <String>[];
      await tester.pumpWidget(
        tier.wrap(
          Row(
            children: [
              for (final label in ['A', 'B'])
                DsButton(label: label, onPressed: () => taps.add(label)),
            ],
          ),
        ),
      );
      final a = tester.getRect(find.text('A'));
      final b = tester.getRect(find.text('B'));
      expect(a.right, b.left);
      expect(b.center.dx - a.center.dx, lessThan(24));
      await tester.tapAt(a.center);
      await tester.tapAt(b.center);
      await tester.tapAt(a.centerRight - const Offset(1, 0));
      expect(taps, ['A', 'B', 'A']);
    });
  }

  for (final mode in DsDateTimeMode.values) {
    testWidgets('disabled picker describes $mode without activation', (
      tester,
    ) async {
      final start = DateTime(2026, 4, 5);
      final end = DateTime(2026, 4, 9);
      const time = TimeOfDay(hour: 14, minute: 35);
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: tier.wrap(
            DsDateTimePicker(
              enabled: false,
              mode: mode,
              initialDate: start,
              initialTime: time,
              initialRange: DsDateTimeRange(start: start, end: end),
              selectTimeLabel: 'Appointment time',
              onDateChanged: (_) => calls++,
              onRangeChanged: (_) => calls++,
              onTimeChanged: (_) => calls++,
            ),
          ),
        ),
      );
      final picker = find.byType(DsDateTimePicker);
      final labels = MaterialLocalizations.of(tester.element(picker));
      final (label, value) = switch (mode) {
        DsDateTimeMode.date => (
          labels.datePickerHelpText,
          labels.formatFullDate(start),
        ),
        DsDateTimeMode.time => (
          'Appointment time',
          labels.formatTimeOfDay(time),
        ),
        DsDateTimeMode.range => (
          labels.dateRangePickerHelpText,
          '${labels.formatFullDate(start)} – ${labels.formatFullDate(end)}',
        ),
      };
      expect(
        tester.getSemantics(picker),
        isSemantics(
          label: label,
          value: value,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      final props = tier.renderers.dateTimePicker.props;
      expect(props.onDateChanged, isNull);
      expect(props.onTimeChanged, isNull);
      expect(props.onRangeChanged, isNull);
      await tester.tap(picker);
      expect(tier.renderers.dateTimePicker.attempts, 0);
      expect(calls, 0);
    });
  }

  for (final obscure in [false, true]) {
    testWidgets('disabled field follows controller with obscureText=$obscure', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Old');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: tier.wrap(
              DsTextField(
                label: 'Name',
                enabled: false,
                controller: controller,
                obscureText: obscure,
              ),
            ),
          ),
        ),
      );
      void checkValue(String text) {
        expect(
          tester.getSemantics(find.byType(DsTextField)),
          isSemantics(
            label: 'Name',
            value: obscure ? '' : text,
            isEnabled: false,
            hasSetTextAction: false,
          ),
        );
      }

      checkValue('Old');
      controller.text = 'New';
      await tester.pumpAndSettle();
      checkValue('New');
    });
  }

  testWidgets('picker resolves scope, widget locale and label overrides', (
    tester,
  ) async {
    Widget scoped(Widget picker) => tier.wrap(
      DsLocaleScope(locale: const Locale('pt', 'BR'), child: picker),
    );
    await tester.pumpWidget(scoped(const DsDateTimePicker()));
    final defaults = tier.renderers.dateTimePicker.props;
    expect(defaults.locale, const Locale('pt', 'BR'));
    expect(defaults.previousMonthTooltip, 'Previous month');
    expect(defaults.nextMonthTooltip, 'Next month');
    expect(defaults.selectTimeLabel, 'Select Time');
    expect(defaults.selectedLabelBuilder('May'), 'Selected: May');
    expect(defaults.rangeStartLabelBuilder('May'), 'From May (pick end)');
    await tester.pumpWidget(
      scoped(
        DsDateTimePicker(
          locale: const Locale('en', 'GB'),
          previousMonthTooltip: 'Back',
          nextMonthTooltip: 'Forward',
          selectTimeLabel: 'Time',
          selectedLabelBuilder: (date) => 'Day $date',
          rangeStartLabelBuilder: (date) => 'Start $date',
        ),
      ),
    );
    final props = tier.renderers.dateTimePicker.props;
    expect(props.locale, const Locale('en', 'GB'));
    expect(props.previousMonthTooltip, 'Back');
    expect(props.nextMonthTooltip, 'Forward');
    expect(props.selectTimeLabel, 'Time');
    expect(props.selectedLabelBuilder('May'), 'Day May');
    expect(props.rangeStartLabelBuilder('May'), 'Start May');
  });

  testWidgets(
    'without app localizations, use platform dates and English tooltips',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      addTearDown(dispatcher.clearLocalesTestValue);
      dispatcher.localesTestValue = const [Locale('ja', 'JP')];
      await tester.pumpWidget(
        tier.wrap(
          const Column(
            children: [
              DsDateTimePicker(),
              DsMenu(items: []),
              DsAlert(title: 'Info'),
            ],
          ),
        ),
      );
      expect(
        tier.renderers.dateTimePicker.props.locale,
        const Locale('ja', 'JP'),
      );
      expect(tier.renderers.menu.props.tooltip, 'Open menu');
      expect(tier.renderers.alert.props.dismissTooltip, 'Dismiss');
      dispatcher.localesTestValue = const [];
      await tester.pumpWidget(tier.wrap(const DsDateTimePicker()));
      expect(
        tier.renderers.dateTimePicker.props.locale,
        const Locale('en', 'US'),
      );
    },
  );

  testWidgets('Material labels and app locale reach renderers', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: tier.wrap(
          const Column(
            children: [
              DsDateTimePicker(),
              DsMenu(items: []),
              DsAlert(title: 'Info'),
              DsTable(columns: [], rows: []),
            ],
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(DsDateTimePicker));
    final labels = MaterialLocalizations.of(context);
    final picker = tier.renderers.dateTimePicker.props;
    expect(picker.locale, Localizations.localeOf(context));
    expect(picker.previousMonthTooltip, labels.previousMonthTooltip);
    expect(picker.nextMonthTooltip, labels.nextMonthTooltip);
    expect(picker.selectTimeLabel, labels.timePickerDialHelpText);
    expect(tier.renderers.menu.props.tooltip, labels.showMenuTooltip);
    expect(
      tier.renderers.alert.props.dismissTooltip,
      labels.modalBarrierDismissLabel,
    );
    expect(tier.renderers.table.props.loadingLabel, 'Loading rows');
    await tester.pumpWidget(
      tier.wrap(
        const Column(
          children: [
            DsMenu(items: [], tooltip: 'Actions'),
            DsAlert(title: 'Info', dismissTooltip: 'Close'),
            DsTable(columns: [], rows: [], loadingLabel: 'Fetching'),
          ],
        ),
      ),
    );
    expect(tier.renderers.menu.props.tooltip, 'Actions');
    expect(tier.renderers.alert.props.dismissTooltip, 'Close');
    expect(tier.renderers.table.props.loadingLabel, 'Fetching');
  });

  testWidgets('read-only retains focus but strips editing and submit actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: tier.wrap(
            DsTextField(
              label: 'Name',
              readOnly: true,
              onChanged: (_) => fail('Changed'),
              onSubmitted: (_) => fail('Submitted'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final props = tier.renderers.textField.props;
    expect(props.enabled, isTrue);
    expect(props.readOnly, isTrue);
    expect(props.onChanged, isNull);
    expect(props.onSubmitted, isNull);
    expect(props.style, DsFieldStyle.outlined);
    expect(props.variant, DsFieldVariant.outline);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('select preserves typed options and normalizes disabled state', (
    tester,
  ) async {
    await tester.pumpWidget(
      tier.wrap(
        DsSelect<int>(
          label: 'Pick',
          items: const [DsSelectItem(value: 1, label: 'One')],
          enabled: false,
          onChanged: (_) => fail('Changed'),
        ),
      ),
    );
    final props = tier.renderers.select.props;
    expect(props.items.single.value, 1);
    expect(props.style, DsFieldStyle.outlined);
    expect(props.enabled, isFalse);
    expect(props.onChanged, isNull);
  });

  testWidgets('group keys wrap and respect controlled selection', (
    tester,
  ) async {
    final changes = <int?>[];
    await tester.pumpWidget(
      tier.wrap(
        DsRadioGroup<int>(
          options: const [
            DsRadioOption(value: 1, label: 'One'),
            DsRadioOption(value: 2, label: 'Two'),
            DsRadioOption(value: 3, label: 'Three'),
          ],
          groupValue: 1,
          onChanged: changes.add,
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, [3, 2]);
  });

  testWidgets('tristate keyboard cycle includes the mixed state', (
    tester,
  ) async {
    final changes = <bool?>[];
    for (final value in [false, true, null]) {
      await tester.pumpWidget(
        tier.wrap(
          DsCheckbox(value: value, tristate: true, onChanged: changes.add),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
    }
    expect(changes, [true, null, false]);
  });

  testWidgets(
    'a disabled menu removes nested actions without mutating the input',
    (tester) async {
      final item = DsMenuItem(
        label: 'Delete',
        destructive: true,
        onSelected: () => fail('Selected'),
      );
      await tester.pumpWidget(tier.wrap(DsMenu(items: [item], enabled: false)));
      final props = tier.renderers.menu.props;
      expect(props.enabled, isFalse);
      expect(props.items.single.onSelected, isNull);
      expect(props.items.single.destructive, isTrue);
      expect(item.onSelected, isNotNull);
    },
  );

  testWidgets(
    'modal delegates to the local renderer and preserves the result type',
    (tester) async {
      const child = Text('Body');
      await tester.pumpWidget(tier.wrap(const SizedBox()));
      final result = await showDsModal<int>(
        tester.element(find.byType(SizedBox)),
        child: child,
      );
      expect(result, 42);
      expect(tier.renderers.modal.props.child, same(child));
      expect(tier.renderers.modal.props.placement, DsModalPlacement.dialog);
    },
  );
}
