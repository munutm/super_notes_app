// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Super Notes';

  @override
  String get searchPlaceholder => 'Search notes...';

  @override
  String get addNote => 'Add Note';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get title => 'Title';

  @override
  String get content => 'Content';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get providerMode => 'Provider Mode';

  @override
  String get blocMode => 'BLoC Mode';

  @override
  String batteryLevel(int level) {
    return 'Battery Level: $level%';
  }

  @override
  String get biometricUnlock => 'Unlock to view secret notes';

  @override
  String get securityPin => 'Security PIN';
}
