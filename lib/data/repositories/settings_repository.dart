import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/domain/models/settings.dart';

/// Keeps the settings of the user on this phone.
class const SettingsRepository(final AppDatabase _database) {
  Future<Settings> load() async {
    return await _database.loadSettings() ?? const Settings();
  }

  Future<void> save(Settings settings) => _database.saveSettings(settings);
}
