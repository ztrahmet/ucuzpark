import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/domain/models/settings.dart';

/// The settings of the user, for the whole app.
class SettingsCubit(final SettingsRepository _repository, super._state)
    extends Cubit<Settings> {
  Future<void> change(Settings settings) {
    emit(settings);
    return _repository.save(settings);
  }
}
