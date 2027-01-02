part of '../ds_contract.dart';

enum DsTierId { starter, shadcn, mix, material }

enum DsDensity { comfortable, standard, compact }

abstract interface class DsTier {
  DsTierId get id;
  DsRendererRegistry get renderers;

  /// Install the native app and apply the token themes and contrast from config.
  Widget buildApp(BuildContext context, DsAppConfig config);
}

@immutable
class DsAppConfig {
  const DsAppConfig({
    required this.brand,
    required this.home,
    required this.themeMode,
    required this.contrastMode,
    required this.density,
    required this.title,
  });

  final BrandConfig brand;
  final Widget home;
  final DsThemeMode themeMode;
  final DsContrastMode contrastMode;
  final DsDensity density;
  final String? title;

  ThemeData get lightTheme => BrandTheme.light(brand);
  ThemeData get darkTheme => BrandTheme.dark(brand);
}

/// A local override also works without an app root in widget tests.
class DsTierScope extends InheritedWidget {
  const DsTierScope({super.key, required this.tier, required super.child});
  final DsTier tier;

  static DsTier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DsTierScope>();
    if (scope == null) {
      throw FlutterError.fromParts([
        ErrorSummary('No DsTierScope found.'),
        ErrorHint(
          'Wrap your app in DsApp or install a DsTierScope for a test or preview.',
        ),
      ]);
    }
    return scope.tier;
  }

  @override
  bool updateShouldNotify(DsTierScope oldWidget) => tier != oldWidget.tier;
}

class DsApp extends StatelessWidget {
  const DsApp({
    super.key,
    required this.tier,
    required this.brand,
    required this.home,
    this.themeMode = DsThemeMode.system,
    this.contrastMode = DsContrastMode.normal,
    this.density = DsDensity.comfortable,
    this.title,
  });

  final DsTier tier;
  final BrandConfig brand;
  final Widget home;
  final DsThemeMode themeMode;
  final DsContrastMode contrastMode;
  final DsDensity density;
  final String? title;

  @override
  Widget build(BuildContext context) => DsTierScope(
    tier: tier,
    child: Builder(
      builder: (context) => tier.buildApp(
        context,
        DsAppConfig(
          brand: brand,
          home: home,
          themeMode: themeMode,
          contrastMode: contrastMode,
          density: density,
          title: title,
        ),
      ),
    ),
  );
}

/// Overrides the app locale for design-system calendars in this subtree.
class DsLocaleScope extends InheritedWidget {
  const DsLocaleScope({super.key, required this.locale, required super.child});

  final Locale locale;

  static Locale? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsLocaleScope>()?.locale;

  @override
  bool updateShouldNotify(DsLocaleScope oldWidget) =>
      locale != oldWidget.locale;
}

MaterialLocalizations? _materialLabels(BuildContext context) =>
    Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
