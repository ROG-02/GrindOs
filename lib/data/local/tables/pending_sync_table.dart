// lib/data/local/tables/pending_sync_table.dart
import 'package:drift/drift.dart';

class PendingSyncTable extends Table {
  TextColumn get id => text()();

  TextColumn get tableNameValue => text().named('table_name')();

  TextColumn get recordId => text().named('record_id')();

  TextColumn get operationType => text()
      .named('operation')
      .customConstraint("NOT NULL CHECK (operation IN ('upsert', 'delete'))")();

  TextColumn get payload => text()();

  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
