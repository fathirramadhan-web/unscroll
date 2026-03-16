import 'package:flutter/widgets.dart';
import 'strings.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) {
    final l = Localizations.localeOf(context);
    return forCode(l.languageCode);
  }

  static AppStrings forCode(String code) {
    return code == 'id' ? const IdStrings() : const EnStrings();
  }
}
