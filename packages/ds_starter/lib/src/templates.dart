import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';

import 'components.dart';

/// Login template with brand panel on expanded layouts.
class DsLoginPage extends StatefulWidget {
  const DsLoginPage({
    super.key,
    this.title = 'Sign in',
    this.subtitle,
    this.onSubmit,
    this.onForgotPassword,
    this.errorText,
    this.submitting = false,
    this.submitLabel = 'Sign in',
    this.forgotPasswordLabel = 'Forgot password',
    this.emailLabel = 'Email',
    this.passwordLabel = 'Password',
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
  });

  final String title;
  final String? subtitle;
  final void Function(String email, String password)? onSubmit;
  final VoidCallback? onForgotPassword;
  final String? errorText;
  final bool submitting;

  /// Submit button label. Defaults to `Sign in`.
  final String submitLabel;

  /// Forgot-password button label. Defaults to `Forgot password`.
  final String forgotPasswordLabel;

  /// Email field label. Defaults to `Email`.
  final String emailLabel;

  /// Password field label. Defaults to `Password`.
  final String passwordLabel;

  /// Tooltip when the password is hidden. Defaults to `Show password`.
  final String showPasswordTooltip;

  /// Tooltip when the password is visible. Defaults to `Hide password`.
  final String hidePasswordTooltip;

  @override
  State<DsLoginPage> createState() => _DsLoginPageState();
}

class _DsLoginPageState extends State<DsLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmit?.call(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final expanded =
        brand.breakpoints.classify(MediaQuery.sizeOf(context).width).index >=
            DsWindowClass.expanded.index;

    final form = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(brand.brandName, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: brand.spacing.sm),
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
            if (widget.subtitle != null) ...[
              SizedBox(height: brand.spacing.xs),
              Text(widget.subtitle!),
            ],
            SizedBox(height: brand.spacing.lg),
            DsTextField(
              label: widget.emailLabel,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            SizedBox(height: brand.spacing.md),
            DsTextField(
              label: widget.passwordLabel,
              controller: _password,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              suffix: IconButton(
                tooltip: _obscure ? widget.showPasswordTooltip : widget.hidePasswordTooltip,
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
            if (widget.errorText != null) ...[
              SizedBox(height: brand.spacing.sm),
              Text(
                widget.errorText!,
                style: TextStyle(color: brand.semantic.danger),
              ),
            ],
            SizedBox(height: brand.spacing.lg),
            DsButton(
              label: widget.submitLabel,
              loading: widget.submitting,
              onPressed: _submit,
            ),
            if (widget.onForgotPassword != null)
              DsButton(
                label: widget.forgotPasswordLabel,
                variant: DsButtonVariant.ghost,
                onPressed: widget.onForgotPassword,
              ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: Row(
        children: [
          if (expanded)
            Expanded(
              child: ColoredBox(
                color: brand.primary,
                child: Center(
                  child: Text(
                    brand.brandName,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(brand.spacing.lg),
                child: form,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One onboarding step.
@immutable
class DsOnboardingStep {
  const DsOnboardingStep({
    required this.title,
    required this.body,
    this.optional = false,
  });

  final String title;
  final Widget body;
  final bool optional;
}

/// Step-by-step onboarding template.
class DsOnboardingPage extends StatefulWidget {
  const DsOnboardingPage({
    super.key,
    required this.steps,
    this.onFinished,
    this.onSkip,
    this.skipLabel = 'Skip',
    this.backLabel = 'Back',
    this.nextLabel = 'Next',
    this.finishLabel = 'Finish',
  });

  final List<DsOnboardingStep> steps;
  final VoidCallback? onFinished;
  final VoidCallback? onSkip;

  /// Defaults to `Skip`.
  final String skipLabel;

  /// Defaults to `Back`.
  final String backLabel;

  /// Defaults to `Next`.
  final String nextLabel;

  /// Defaults to `Finish`.
  final String finishLabel;

  @override
  State<DsOnboardingPage> createState() => _DsOnboardingPageState();
}

class _DsOnboardingPageState extends State<DsOnboardingPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final step = widget.steps[_index];
    final last = _index == widget.steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(brand.brandName),
        actions: [
          if (step.optional || widget.onSkip != null)
            DsButton(
              label: widget.skipLabel,
              variant: DsButtonVariant.ghost,
              onPressed: widget.onSkip ?? _next,
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(brand.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_index + 1) / widget.steps.length,
              color: brand.primary,
            ),
            SizedBox(height: brand.spacing.lg),
            Text(step.title, style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: brand.spacing.md),
            Expanded(child: step.body),
            Row(
              children: [
                if (_index > 0)
                  DsButton(
                    label: widget.backLabel,
                    variant: DsButtonVariant.ghost,
                    onPressed: () => setState(() => _index -= 1),
                  ),
                const Spacer(),
                DsButton(
                  label: last ? widget.finishLabel : widget.nextLabel,
                  onPressed: last ? widget.onFinished : _next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _next() {
    if (_index < widget.steps.length - 1) {
      setState(() => _index += 1);
    }
  }
}

/// Convenience app that wires [BrandConfig] into Material themes.
class DsStarterApp extends StatelessWidget {
  const DsStarterApp({
    super.key,
    required this.brand,
    required this.home,
    this.themeMode = ThemeMode.system,
  });

  final BrandConfig brand;
  final Widget home;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: brand.brandName,
      theme: BrandTheme.light(brand),
      darkTheme: BrandTheme.dark(brand),
      themeMode: themeMode,
      home: DsCatalogScope(look: DsVisualLook.starter, child: home),
    );
  }
}
