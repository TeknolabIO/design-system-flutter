import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(
  Widget child, {
  Locale locale = const Locale('en', 'US'),
  bool delegates = false,
  Locale? scopeLocale,
}) {
  Widget body = Scaffold(body: Center(child: child));
  if (scopeLocale != null) {
    body = DsLocaleScope(locale: scopeLocale, child: body);
  }
  return MaterialApp(
    locale: locale,
    localizationsDelegates: delegates
        ? GlobalMaterialLocalizations.delegates
        : null,
    supportedLocales: delegates
        ? const [
            Locale('en', 'US'),
            Locale('pt', 'BR'),
            Locale('es', 'ES'),
            Locale('fr', 'FR'),
            Locale('de', 'DE'),
            Locale('ja', 'JP'),
          ]
        : const [Locale('en', 'US')],
    home: body,
  );
}

List<String> _texts(WidgetTester tester) {
  return tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? '')
      .where((text) => text.isNotEmpty)
      .toList();
}

void main() {
  final march = DateTime(2026, 3, 15);

  testWidgets('en_US calendar uses English months, weekdays and Sunday first', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(DsDateTimePicker(initialDate: march), locale: const Locale('en', 'US')),
    );
    expect(find.text('March 2026'), findsOneWidget);
    final texts = _texts(tester);
    expect(texts.indexOf('Sun'), lessThan(texts.indexOf('Mon')));
    expect(texts, containsAll(['Sun', 'Mon', 'Sat']));
    expect(find.text('Selected: Mar 15, 2026'), findsOneWidget);
  });

  testWidgets('pt_BR calendar uses Portuguese months and weekdays', (tester) async {
    await tester.pumpWidget(
      _app(
        DsDateTimePicker(initialDate: march),
        locale: const Locale('pt', 'BR'),
        delegates: true,
      ),
    );
    expect(find.text('março de 2026'), findsOneWidget);
    final texts = _texts(tester);
    // intl FIRSTDAYOFWEEK for pt_BR is Sunday, same as en_US.
    expect(texts.indexOf('dom.'), lessThan(texts.indexOf('seg.')));
    expect(texts, contains('sáb.'));
    expect(find.text('Selected: 15 de mar. de 2026'), findsOneWidget);
    expect(find.byTooltip('Mês anterior'), findsOneWidget);
    expect(find.byTooltip('Próximo mês'), findsOneWidget);
  });

  testWidgets('es_ES calendar starts the week on Monday', (tester) async {
    await tester.pumpWidget(
      _app(
        DsDateTimePicker(initialDate: march),
        locale: const Locale('es', 'ES'),
        delegates: true,
      ),
    );
    expect(find.text('marzo de 2026'), findsOneWidget);
    final texts = _texts(tester);
    expect(texts.indexOf('lun'), lessThan(texts.indexOf('dom')));
  });

  testWidgets('explicit locale override beats the app locale and the scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        DsDateTimePicker(
          initialDate: march,
          locale: const Locale('fr', 'FR'),
        ),
        locale: const Locale('en', 'US'),
        scopeLocale: const Locale('de', 'DE'),
      ),
    );
    expect(find.text('mars 2026'), findsOneWidget);
    expect(find.text('March 2026'), findsNothing);
    expect(find.text('März 2026'), findsNothing);
  });

  testWidgets('DsLocaleScope beats the app locale', (tester) async {
    await tester.pumpWidget(
      _app(
        DsDateTimePicker(initialDate: march),
        locale: const Locale('en', 'US'),
        scopeLocale: const Locale('ja', 'JP'),
      ),
    );
    expect(find.text('2026年3月'), findsOneWidget);
  });

  testWidgets('time display follows the locale', (tester) async {
    await tester.pumpWidget(
      _app(
        const DsDateTimePicker(
          mode: DsDateTimeMode.time,
          initialTime: TimeOfDay(hour: 14, minute: 5),
        ),
        locale: const Locale('en', 'US'),
      ),
    );
    expect(find.textContaining('2:05'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        const DsDateTimePicker(
          mode: DsDateTimeMode.time,
          initialTime: TimeOfDay(hour: 14, minute: 5),
          locale: Locale('pt', 'BR'),
        ),
        locale: const Locale('en', 'US'),
      ),
    );
    expect(find.text('14:05'), findsOneWidget);
  });

  testWidgets('tooltips use MaterialLocalizations when delegates are present', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsPagination(page: 2, pageCount: 4, onPageChanged: (_) {}),
            DsAlert(title: 'Aviso', onDismiss: () {}),
            DsMenu(items: [DsMenuItem(label: 'Editar')]),
          ],
        ),
        locale: const Locale('pt', 'BR'),
        delegates: true,
      ),
    );
    expect(find.byTooltip('Página anterior'), findsOneWidget);
    expect(find.byTooltip('Próxima página'), findsOneWidget);
    expect(find.byTooltip('Dispensar'), findsOneWidget);
    expect(find.byTooltip('Mostrar menu'), findsOneWidget);
  });

  testWidgets('calendar follows a locale override without localization delegates', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        DsDateTimePicker(
          initialDate: march,
          locale: const Locale('pt', 'BR'),
        ),
      ),
    );
    expect(find.text('março de 2026'), findsOneWidget);
    expect(find.byTooltip('Previous month'), findsOneWidget);
  });

  testWidgets('tooltips stay English without translated delegates', (tester) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsPagination(page: 2, pageCount: 4, onPageChanged: (_) {}),
            const DsQuantityStepper(value: 1),
            DsAlert(title: 'Notice', onDismiss: () {}),
          ],
        ),
        locale: const Locale('pt', 'BR'),
      ),
    );
    expect(find.byTooltip('Previous page'), findsOneWidget);
    expect(find.byTooltip('Next page'), findsOneWidget);
    expect(find.byTooltip('Decrease'), findsOneWidget);
    expect(find.byTooltip('Increase'), findsOneWidget);
    expect(find.byTooltip('Dismiss'), findsOneWidget);
  });

  testWidgets('tooltip overrides win over MaterialLocalizations', (tester) async {
    await tester.pumpWidget(
      _app(
        DsPagination(
          page: 2,
          pageCount: 4,
          onPageChanged: (_) {},
          previousPageTooltip: 'Voltar',
          nextPageTooltip: 'Avançar',
        ),
        locale: const Locale('pt', 'BR'),
        delegates: true,
      ),
    );
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.byTooltip('Avançar'), findsOneWidget);
  });
}
