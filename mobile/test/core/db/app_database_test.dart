import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pace/core/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('schema version 1 opens and stores sync state', () async {
    expect(db.schemaVersion, 1);
    expect(await db.readSyncValue('last_pull'), isNull);

    await db.writeSyncValue('last_pull', '2026-12-15T00:00:00Z');
    await db.writeSyncValue('last_pull', '2026-12-16T00:00:00Z');

    expect(await db.readSyncValue('last_pull'), '2026-12-16T00:00:00Z');
  });
}
