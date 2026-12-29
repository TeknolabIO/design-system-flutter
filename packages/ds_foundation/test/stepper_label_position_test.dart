import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _steps = ['Account', 'Workspace', 'Review'];
const _long = [
  'Create your account',
  'Configure the workspace settings',
  'Review and finish onboarding',
];

Widget _host(Widget child, {double width = 640}) {
  return MaterialApp(
    theme: BrandTheme.light(const BrandConfig()),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

Rect _circle(WidgetTester tester, int index) {
  final circles = find.byWidgetPredicate((widget) {
    if (widget is! Container) return false;
    final decoration = widget.decoration;
    return decoration is BoxDecoration && decoration.shape == BoxShape.circle;
  });
  return tester.getRect(circles.at(index));
}

void main() {
  testWidgets('default label position is right and matches the previous beside layout', (tester) async {
    await tester.pumpWidget(_host(const DsStepper(steps: _steps, currentIndex: 1)));
    final stepper = tester.widget<DsStepper>(find.byType(DsStepper));
    expect(stepper.labelPosition, DsStepLabelPosition.right);

    for (var i = 0; i < _steps.length; i++) {
      final circle = _circle(tester, i);
      final label = tester.getRect(find.text(_steps[i]));
      expect(label.left, greaterThanOrEqualTo(circle.right));
      expect((label.center.dy - circle.center.dy).abs(), lessThan(1.0));
    }
    final text = tester.widget<Text>(find.text('Workspace'));
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('right label sits beside the circle', (tester) async {
    await tester.pumpWidget(
      _host(const DsStepper(steps: _steps, currentIndex: 1, labelPosition: DsStepLabelPosition.right)),
    );
    final circle = _circle(tester, 1);
    final label = tester.getRect(find.text('Workspace'));
    expect(label.left, greaterThanOrEqualTo(circle.right));
  });

  testWidgets('left label mirrors right', (tester) async {
    await tester.pumpWidget(
      _host(const DsStepper(steps: _steps, currentIndex: 1, labelPosition: DsStepLabelPosition.left)),
    );
    for (var i = 0; i < _steps.length; i++) {
      final circle = _circle(tester, i);
      final label = tester.getRect(find.text(_steps[i]));
      expect(label.right, lessThanOrEqualTo(circle.left));
      expect((label.center.dy - circle.center.dy).abs(), lessThan(1.0));
    }
  });

  testWidgets('bottom label is centred under the circle', (tester) async {
    await tester.pumpWidget(
      _host(const DsStepper(steps: _steps, currentIndex: 1, labelPosition: DsStepLabelPosition.bottom)),
    );
    for (var i = 0; i < _steps.length; i++) {
      final circle = _circle(tester, i);
      final label = tester.getRect(find.text(_steps[i]));
      expect(label.top, greaterThanOrEqualTo(circle.bottom));
      expect((label.center.dx - circle.center.dx).abs(), lessThan(1.0));
    }
  });

  testWidgets('top label is centred above the circle', (tester) async {
    await tester.pumpWidget(
      _host(const DsStepper(steps: _steps, currentIndex: 1, labelPosition: DsStepLabelPosition.top)),
    );
    for (var i = 0; i < _steps.length; i++) {
      final circle = _circle(tester, i);
      final label = tester.getRect(find.text(_steps[i]));
      expect(label.bottom, lessThanOrEqualTo(circle.top));
      expect((label.center.dx - circle.center.dx).abs(), lessThan(1.0));
    }
  });

  testWidgets('bottom does not ellipsize a long label and wraps onto two lines', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsStepper(
          steps: _long,
          currentIndex: 1,
          labelPosition: DsStepLabelPosition.bottom,
        ),
        width: 390,
      ),
    );
    for (final label in _long) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.overflow, isNot(TextOverflow.ellipsis));
      expect(text.maxLines, 2);
      expect(text.textAlign, TextAlign.center);
    }
    final wrapped = tester.getRect(find.text('Configure the workspace settings'));
    expect(wrapped.height, greaterThan(16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom steps are evenly distributed and connectors meet circle centres', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsStepper(
          steps: _long,
          currentIndex: 1,
          labelPosition: DsStepLabelPosition.bottom,
        ),
        width: 390,
      ),
    );
    final a = _circle(tester, 0);
    final b = _circle(tester, 1);
    final c = _circle(tester, 2);
    expect((b.center.dx - a.center.dx) - (c.center.dx - b.center.dx), closeTo(0, 1));
    expect((a.center.dy - b.center.dy).abs(), lessThan(1));
    expect((b.center.dy - c.center.dy).abs(), lessThan(1));
  });
}
