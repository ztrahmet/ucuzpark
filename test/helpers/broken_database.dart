import 'package:ucuzpark/data/database/app_database.dart';

extension BrokenDatabase on AppDatabase {
  /// Makes everything that is read or saved from now on fail.
  Future<void> breakDown() async {
    for (final table in allTables) {
      await customStatement('DROP TABLE ${table.actualTableName}');
    }
  }
}
