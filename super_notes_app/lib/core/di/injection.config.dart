// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../data/datasources/data_export_service.dart' as _i423;
import '../../data/datasources/database_helper.dart' as _i778;
import '../../data/datasources/native_bridge.dart' as _i107;
import '../../data/repositories/notes_repository_impl.dart' as _i252;
import '../../domain/repositories/notes_repository.dart' as _i415;
import '../../features/notes/bloc/notes_bloc.dart' as _i940;
import '../../features/notes/provider/notes_provider.dart' as _i548;
import '../services/pin_service.dart' as _i845;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i845.PinService>(() => _i845.PinService());
    gh.lazySingleton<_i423.DataExportService>(() => _i423.DataExportService());
    gh.lazySingleton<_i778.DatabaseHelper>(() => _i778.DatabaseHelper());
    gh.lazySingleton<_i107.NativeBridge>(() => _i107.NativeBridge());
    gh.lazySingleton<_i415.NotesRepository>(
      () => _i252.NotesRepositoryImpl(
        gh<_i778.DatabaseHelper>(),
        gh<_i107.NativeBridge>(),
      ),
    );
    gh.factory<_i940.NotesBloc>(
      () => _i940.NotesBloc(
        gh<_i415.NotesRepository>(),
        gh<_i423.DataExportService>(),
      ),
    );
    gh.factory<_i548.NotesProvider>(
      () => _i548.NotesProvider(
        gh<_i415.NotesRepository>(),
        gh<_i423.DataExportService>(),
      ),
    );
    return this;
  }
}
