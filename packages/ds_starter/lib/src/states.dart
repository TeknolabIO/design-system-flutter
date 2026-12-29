import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'components.dart';

class DsEmptyState extends StatelessWidget {
  const DsEmptyState({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(brand.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: brand.neutrals.muted),
            SizedBox(height: brand.spacing.md),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              SizedBox(height: brand.spacing.sm),
              Text(message!, textAlign: TextAlign.center),
            ],
            if (actionLabel != null) ...[
              SizedBox(height: brand.spacing.md),
              DsButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class DsLoadingState extends StatelessWidget {
  const DsLoadingState({super.key, this.label = 'Loading'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          SizedBox(height: context.brand.spacing.md),
          Text(label),
        ],
      ),
    );
  }
}

class DsErrorState extends StatelessWidget {
  const DsErrorState({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;

  /// Retry action label. Defaults to `Try again`.
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return DsEmptyState(
      title: title,
      message: message,
      icon: Icons.error_outline,
      actionLabel: onRetry == null ? null : retryLabel,
      onAction: onRetry,
    );
  }
}
