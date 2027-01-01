import 'package:ds_contract/ds_contract.dart';
import 'package:ds_tokens/ds_tokens.dart' show DsTokens;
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
    return const Focus(autofocus: true, child: SizedBox());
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

  testWidgets('read-only retains focus but strips editing and submit actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      tier.wrap(
        DsTextField(
          label: 'Name',
          readOnly: true,
          onChanged: (_) => fail('Changed'),
          onSubmitted: (_) => fail('Submitted'),
        ),
      ),
    );
    await tester.pump();
    final props = tier.renderers.textField.props;
    expect(props.enabled, isTrue);
    expect(props.readOnly, isTrue);
    expect(props.onChanged, isNull);
    expect(props.onSubmitted, isNull);
    expect(props.style, DsFieldStyle.outlined);
    expect(props.variant, DsFieldVariant.outline);
    expect(Focus.of(tester.element(find.byType(SizedBox))).hasFocus, isTrue);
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
