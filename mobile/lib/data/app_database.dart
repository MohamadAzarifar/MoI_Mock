import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../domain/entities/entity.dart';
part 'app_database.g.dart';

class Documents extends Table {
  TextColumn get kind => text()();
  TextColumn get documentId => text()();
  TextColumn get ownerId => text().withDefault(const Constant(''))();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {kind, documentId};
}

@DriftDatabase(tables: [Documents])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'citizen_demo',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );
  @override
  int get schemaVersion => 1;
  Future<List<Entity>> load() async => (await select(documents).get())
      .map(
        (row) => Entity(
          row.kind,
          row.documentId,
          jsonDecode(row.payload) as Map<String, dynamic>,
        ),
      )
      .toList();
  Future<void> commit(Map<String, Entity> before, Map<String, Entity> after) =>
      transaction(() async {
        for (final entry in before.entries) {
          if (!after.containsKey(entry.key)) {
            await (delete(documents)..where(
                  (d) =>
                      d.kind.equals(entry.value.kind) &
                      d.documentId.equals(entry.value.id),
                ))
                .go();
          }
        }
        await batch((b) {
          for (final entry in after.entries) {
            if (before[entry.key] != entry.value) {
              final e = entry.value;
              b.insert(
                documents,
                DocumentsCompanion.insert(
                  kind: e.kind,
                  documentId: e.id,
                  ownerId: Value(e.ownerId),
                  payload: jsonEncode(e.data),
                ),
                mode: InsertMode.insertOrReplace,
              );
            }
          }
        });
      });
}
