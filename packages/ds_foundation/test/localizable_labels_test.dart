import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
      theme: BrandTheme.light(const BrandConfig()),
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('DsOnboardingTemplate default step label stays STEP X OF Y', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsOnboardingTemplate(
          steps: ['One', 'Two', 'Three'],
          currentStep: 1,
          title: 'Workspace',
          child: Text('body'),
        ),
      ),
    );
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
  });

  testWidgets('DsOnboardingTemplate custom stepLabelBuilder renders', (tester) async {
    await tester.pumpWidget(
      _host(
        DsOnboardingTemplate(
          steps: const ['One', 'Two', 'Three'],
          currentStep: 1,
          title: 'Workspace',
          stepLabelBuilder: (current, total) => 'Passo $current de $total',
          child: const Text('body'),
        ),
      ),
    );
    expect(find.text('Passo 2 de 3'), findsOneWidget);
    expect(find.text('STEP 2 OF 3'), findsNothing);
  });

  testWidgets('DsFilterBar clear label defaults to Clear and can be replaced', (tester) async {
    await tester.pumpWidget(_host(DsFilterBar(onClear: () {})));
    expect(find.text('Clear'), findsOneWidget);
    await tester.pumpWidget(_host(DsFilterBar(onClear: () {}, clearLabel: 'Limpar')));
    expect(find.text('Limpar'), findsOneWidget);
    expect(find.text('Clear'), findsNothing);
  });

  testWidgets('DsDetailTemplate headings default and can be replaced', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsDetailTemplate(
          title: 'Node',
          body: Text('body'),
          metadata: [DsDetailMetaItem(label: 'Id', value: Text('1'))],
          timeline: [DsTimelineItem(title: 'Created', timestamp: 'today')],
        ),
      ),
    );
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Activity Timeline'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        const DsDetailTemplate(
          title: 'Node',
          body: Text('body'),
          metadata: [DsDetailMetaItem(label: 'Id', value: Text('1'))],
          timeline: [DsTimelineItem(title: 'Created', timestamp: 'today')],
          detailsLabel: 'Detalhes',
          timelineLabel: 'Linha do tempo',
        ),
      ),
    );
    expect(find.text('Detalhes'), findsOneWidget);
    expect(find.text('Linha do tempo'), findsOneWidget);
  });

  testWidgets('DsCatalogTable loading label defaults and can be replaced', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsCatalogTable(
          columns: [DsTableColumn(label: 'Name')],
          rows: [],
          status: DsTableStatus.loading,
        ),
      ),
    );
    expect(find.text('Loading rows'), findsOneWidget);
    await tester.pumpWidget(
      _host(
        const DsCatalogTable(
          columns: [DsTableColumn(label: 'Name')],
          rows: [],
          status: DsTableStatus.loading,
          loadingLabel: 'Carregando',
        ),
      ),
    );
    expect(find.text('Carregando'), findsOneWidget);
  });
}
