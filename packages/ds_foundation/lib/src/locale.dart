import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/intl.dart';

/// App-level locale for design-system dates and calendars.
///
/// Place it above the widgets that should share one locale, typically around
/// the app root. A widget's own `locale` argument wins over this scope.
class DsLocaleScope extends InheritedWidget {
  const DsLocaleScope({
    super.key,
    required this.locale,
    required super.child,
  });

  /// Locale used when a date widget does not set its own [Locale].
  final Locale locale;

  /// Nearest app-level locale, or null when no [DsLocaleScope] is above [context].
  static Locale? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DsLocaleScope>()?.locale;
  }

  @override
  bool updateShouldNotify(DsLocaleScope oldWidget) => locale != oldWidget.locale;
}

bool _dateSymbolsReady = false;

/// Loads bundled `intl` date symbols.
///
/// The local symbol table is compiled into the package, including on web and
/// Wasm, and [initializeDateFormatting] completes synchronously. Calling this
/// more than once is safe. Apps do not need to call it.
void dsEnsureDateFormatting() {
  if (_dateSymbolsReady) return;
  initializeDateFormatting();
  _dateSymbolsReady = true;
}

/// Resolves the locale for calendar names and date/time formatting.
///
/// Order: [override], [DsLocaleScope], `Localizations.maybeLocaleOf`, the
/// platform locale, then `en_US`.
Locale dsResolveLocale(BuildContext context, [Locale? override]) {
  if (override != null) return override;
  final scoped = DsLocaleScope.maybeOf(context);
  if (scoped != null) return scoped;
  final localized = Localizations.maybeLocaleOf(context);
  if (localized != null) return localized;
  return WidgetsBinding.instance.platformDispatcher.locale;
}

String _localeName(Locale locale) {
  final country = locale.countryCode;
  if (country != null && country.isNotEmpty) {
    return '${locale.languageCode}_$country';
  }
  final script = locale.scriptCode;
  if (script != null && script.isNotEmpty) {
    return '${locale.languageCode}_$script';
  }
  return locale.languageCode;
}

/// `intl` locale name for [locale], falling back from region to language to `en_US`.
String dsIntlLocaleName(Locale locale) {
  dsEnsureDateFormatting();
  final candidates = <String>[
    _localeName(locale),
    locale.languageCode,
    'en_US',
  ];
  for (final candidate in candidates) {
    if (DateFormat.localeExists(candidate)) return candidate;
  }
  return 'en_US';
}

DateSymbols _symbols(String localeName) {
  dsEnsureDateFormatting();
  final map = dateTimeSymbolMap();
  return map[localeName] ?? map['en_US']!;
}

/// Calendar labels and formatters for one resolved locale.
class DsCalendarLocale {
  DsCalendarLocale._(this.locale, this.intlLocale);

  /// Resolves [override] with [dsResolveLocale] and loads that locale's symbols.
  factory DsCalendarLocale.of(BuildContext context, [Locale? override]) {
    final locale = dsResolveLocale(context, override);
    return DsCalendarLocale._(locale, dsIntlLocaleName(locale));
  }

  /// Locale chosen by the resolution order.
  final Locale locale;

  /// `intl` locale actually used after fallback.
  final String intlLocale;

  DateSymbols get _data => _symbols(intlLocale);

  /// Month and year heading, for example `March 2026` or `março de 2026`.
  String monthYear(DateTime month) => DateFormat.yMMMM(intlLocale).format(month);

  /// Medium date, for example `Mar 15, 2026` or `15 de mar. de 2026`.
  String mediumDate(DateTime date) => DateFormat.yMMMd(intlLocale).format(date);

  /// Locale time, for example `2:05 PM` or `14:05`.
  String time(TimeOfDay time) {
    final date = DateTime(2000, 1, 1, time.hour, time.minute);
    return DateFormat.jm(intlLocale).format(date);
  }

  /// Dart weekday (`DateTime.monday` = 1 … `DateTime.sunday` = 7) of the first
  /// column.
  ///
  /// `intl` stores `FIRSTDAYOFWEEK` as 0 = Monday … 6 = Sunday.
  int get firstWeekday {
    final first = _data.FIRSTDAYOFWEEK;
    return first == 6 ? DateTime.sunday : first + 1;
  }

  /// Short weekday names in calendar order, starting at [firstWeekday].
  List<String> get weekdayLabels {
    final short = _data.SHORTWEEKDAYS;
    // SHORTWEEKDAYS is Sunday-first. Sunday is Dart weekday 7, index 0.
    final startIndex = firstWeekday % 7;
    return <String>[
      for (var i = 0; i < 7; i++) short[(startIndex + i) % 7],
    ];
  }

  /// Empty cells before day 1 when the month starts on [monthStartWeekday]
  /// (`DateTime.weekday`).
  int leadingBlanks(int monthStartWeekday) {
    return (monthStartWeekday - firstWeekday + 7) % 7;
  }
}

/// Material strings for the current context, or null when the app did not
/// install a [MaterialLocalizations] delegate.
///
/// [MaterialApp] installs English [DefaultMaterialLocalizations] by itself.
/// Translated strings need `flutter_localizations` delegates.
MaterialLocalizations? dsMaterialLocalizations(BuildContext context) {
  return Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
}
