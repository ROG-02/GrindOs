// lib/data/repositories/sync_repository.dart
import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

class PendingSyncRecord {
  const PendingSyncRecord({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.operation,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String tableName;
  final String recordId;
  final String operation;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
}

abstract class SyncRepository {
  Future<void> queueUpsert({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  });

  Future<void> queueDelete({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  });

  Future<List<Map<String, dynamic>>> pullRemoteTable(
    String tableName, {
    DateTime? newerThan,
  });

  Future<void> upsertRemote({
    required String tableName,
    required Map<String, dynamic> payload,
  });

  Future<void> deleteRemote({required String tableName, required String id});

  Future<List<PendingSyncRecord>> getPendingSync();

  Future<void> removePendingById(String id);
}

class SupabaseSyncRepository implements SyncRepository {
  SupabaseSyncRepository({
    required SupabaseClient supabase,
    required List<PendingSyncRecord> Function() loadPending,
    required Future<void> Function(PendingSyncRecord record) savePending,
    required Future<void> Function(String id) deletePending,
  }) : _supabase = supabase,
       _loadPending = loadPending,
       _savePending = savePending,
       _deletePending = deletePending;

  final SupabaseClient _supabase;
  final List<PendingSyncRecord> Function() _loadPending;
  final Future<void> Function(PendingSyncRecord record) _savePending;
  final Future<void> Function(String id) _deletePending;

  @override
  Future<void> queueUpsert({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    final record = PendingSyncRecord(
      id: '${tableName}_$recordId',
      tableName: tableName,
      recordId: recordId,
      operation: 'upsert',
      payload: jsonDecode(jsonEncode(payload)) as Map<String, dynamic>,
      createdAt: DateTime.now(),
    );
    await _savePending(record);
  }

  @override
  Future<void> queueDelete({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    final record = PendingSyncRecord(
      id: '${tableName}_$recordId',
      tableName: tableName,
      recordId: recordId,
      operation: 'delete',
      payload: payload,
      createdAt: DateTime.now(),
    );
    await _savePending(record);
  }

  @override
  Future<List<Map<String, dynamic>>> pullRemoteTable(
    String tableName, {
    DateTime? newerThan,
  }) async {
    var request = _supabase.from(tableName).select();
    if (newerThan != null) {
      request = request.gte('updated_at', newerThan.toIso8601String());
    }
    final rows = await request;
    return (rows as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  @override
  Future<void> upsertRemote({
    required String tableName,
    required Map<String, dynamic> payload,
  }) async {
    await _supabase.from(tableName).upsert(payload);
  }

  @override
  Future<void> deleteRemote({
    required String tableName,
    required String id,
  }) async {
    await _supabase.from(tableName).delete().eq('id', id);
  }

  @override
  Future<List<PendingSyncRecord>> getPendingSync() async {
    final rows = _loadPending();
    rows.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return rows;
  }

  @override
  Future<void> removePendingById(String id) => _deletePending(id);
}
