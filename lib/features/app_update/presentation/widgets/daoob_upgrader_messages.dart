import 'package:upgrader/upgrader.dart';

/// Localized `UpgraderMessages` for English, Arabic (RTL), and Italian.
class DaoobUpgraderMessages extends UpgraderMessages {
  DaoobUpgraderMessages({required String code}) : super(code: code);

  @override
  String get title => switch (languageCode) {
        'ar' => 'تحديث جديد متوفر!',
        'it' => 'Nuovo aggiornamento disponibile!',
        _ => 'Update Available!',
      };

  @override
  String get body => switch (languageCode) {
        'ar' =>
          'يتوفر إصدار جديد من دَؤوب ({{currentAppStoreVersion}}) مع تحسينات مهمة. إصدارك الحالي هو {{currentInstalledVersion}}.',
        'it' =>
          "È disponibile una nuova versione di Da'oob ({{currentAppStoreVersion}}). La tua versione attuale è {{currentInstalledVersion}}.",
        _ =>
          "A new version of Da'oob ({{currentAppStoreVersion}}) is available with important improvements. You currently have {{currentInstalledVersion}}.",
      };

  @override
  String get prompt => switch (languageCode) {
        'ar' => 'يرجى التحديث الآن للمتابعة.',
        'it' => 'Aggiorna ora per continuare.',
        _ => 'Please update now to continue.',
      };

  @override
  String get buttonTitleUpdate => switch (languageCode) {
        'ar' => 'تحديث الآن',
        'it' => 'Aggiorna ora',
        _ => 'Update Now',
      };
}
