// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Súper Notas';

  @override
  String get searchPlaceholder => 'Buscar notas...';

  @override
  String get addNote => 'Añadir Nota';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get title => 'Título';

  @override
  String get content => 'Contenido';

  @override
  String get settings => 'Ajustes';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get providerMode => 'Modo Provider';

  @override
  String get blocMode => 'Modo BLoC';

  @override
  String batteryLevel(int level) {
    return 'Nivel de Batería: $level%';
  }

  @override
  String get biometricUnlock => 'Desbloquear para ver notas secretas';

  @override
  String get securityPin => 'PIN de Seguridad';
}
