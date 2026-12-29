import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
      theme: BrandTheme.light(const BrandConfig()),
      home: child,
    );

void main() {
  testWidgets('DsOnboardingPage default labels stay English', (tester) async {
    await tester.pumpWidget(
      _host(
        DsOnboardingPage(
          steps: const [
            DsOnboardingStep(title: 'One', body: Text('a')),
            DsOnboardingStep(title: 'Two', body: Text('b')),
          ],
          onSkip: () {},
        ),
      ),
    );
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
  });

  testWidgets('DsOnboardingPage custom labels render', (tester) async {
    await tester.pumpWidget(
      _host(
        DsOnboardingPage(
          steps: const [
            DsOnboardingStep(title: 'One', body: Text('a')),
            DsOnboardingStep(title: 'Two', body: Text('b')),
          ],
          onSkip: () {},
          skipLabel: 'Pular',
          nextLabel: 'Proximo',
          backLabel: 'Voltar',
          finishLabel: 'Concluir',
        ),
      ),
    );
    expect(find.text('Pular'), findsOneWidget);
    expect(find.text('Proximo'), findsOneWidget);
    await tester.tap(find.text('Proximo'));
    await tester.pump();
    expect(find.text('Voltar'), findsOneWidget);
    expect(find.text('Concluir'), findsOneWidget);
  });

  testWidgets('DsLoginPage default labels stay English', (tester) async {
    await tester.pumpWidget(_host(DsLoginPage(onForgotPassword: () {})));
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password'), findsOneWidget);
  });

  testWidgets('DsLoginPage custom labels render', (tester) async {
    await tester.pumpWidget(
      _host(
        DsLoginPage(
          onForgotPassword: () {},
          title: 'Entrar',
          submitLabel: 'Entrar',
          emailLabel: 'E-mail',
          passwordLabel: 'Senha',
          forgotPasswordLabel: 'Esqueci a senha',
        ),
      ),
    );
    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Esqueci a senha'), findsOneWidget);
  });

  testWidgets('DsErrorState retry label defaults and can be replaced', (tester) async {
    await tester.pumpWidget(_host(Scaffold(body: DsErrorState(title: 'Erro', onRetry: () {}))));
    expect(find.text('Try again'), findsOneWidget);
    await tester.pumpWidget(
      _host(Scaffold(body: DsErrorState(title: 'Erro', onRetry: () {}, retryLabel: 'Tentar de novo'))),
    );
    expect(find.text('Tentar de novo'), findsOneWidget);
  });
}
