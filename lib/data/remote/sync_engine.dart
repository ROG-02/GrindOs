// lib/data/remote/sync_engine.dart
import 'dart:developer' as developer;

import 'package:grindos/data/repositories/sync_repository.dart';

class SyncEngine {
  SyncEngine({
    required SyncRepository repository,
    required Future<DateTime?> Function(String tableName) getLastLocalUpdatedAt,
    required Future<void> Function(String tableName, Map<String, dynamic> row)
    mergeRowIntoLocal,
    required Future<void> Function() runStreakCheck,
  }) : _repository = repository,
       _getLastLocalUpdatedAt = getLastLocalUpdatedAt,
       _mergeRowIntoLocal = mergeRowIntoLocal,
       _runStreakCheck = runStreakCheck;

  final SyncRepository _repository;
  final Future<DateTime?> Function(String tableName) _getLastLocalUpdatedAt;
  final Future<void> Function(String tableName, Map<String, dynamic> row)
  _mergeRowIntoLocal;
  final Future<void> Function() _runStreakCheck;

  static const List<String> _syncTables = <String>[
    'users',
    'streak_state',
    'daily_logs',
    'workout_sessions',
    'exercise_logs',
  ];

  Future<void> enqueueUpsert({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await _repository.upsertRemote(tableName: tableName, payload: payload);
    } catch (e) {
      // Log error for debugging - remote upsert failed, queueing for retry
      developer.log(
        'Remote upsert failed for $tableName/$recordId',
        name: 'SyncEngine',
        error: e,
      );
      await _repository.queueUpsert(
        tableName: tableName,
        recordId: recordId,
        payload: payload,
      );
    }
  }

  Future<void> enqueueDelete({
    required String tableName,
    required String recordId,
  }) async {
    try {
      await _repository.deleteRemote(tableName: tableName, id: recordId);
    } catch (e) {
      // Log error for debugging - remote delete failed, queueing for retry
      developer.log(
        'Remote delete failed for $tableName/$recordId',
        name: 'SyncEngine',
        error: e,
      );
      await _repository.queueDelete(
        tableName: tableName,
        recordId: recordId,
        payload: <String, dynamic>{'id': recordId},
      );
    }
  }

  Future<void> syncOnAppStart() async {
    await _pullRemoteToLocal();
    await _flushPendingQueue();
    await _runStreakCheck();
  }

  Future<void> _pullRemoteToLocal() async {
    for (final table in _syncTables) {
      final localUpdatedAt = await _getLastLocalUpdatedAt(table);
      final remoteRows = await _repository.pullRemoteTable(
        table,
        newerThan: localUpdatedAt,
      );
      for (final row in remoteRows) {
        await _mergeRowIntoLocal(table, row);
      }
    }
  }

  Future<void> _flushPendingQueue() async {
    final pendingRecords = await _repository.getPendingSync();
    for (final record in pendingRecords) {
      try {
        if (record.operation == 'upsert') {
          await _repository.upsertRemote(
            tableName: record.tableName,
            payload: record.payload,
          );
        } else {
          await _repository.deleteRemote(
            tableName: record.tableName,
            id: record.recordId,
          );
        }
        await _repository.removePendingById(record.id);
      } catch (e) {
        // Log error - stop at first failure to preserve ordering for retries
        developer.log(
          'Flush pending queue failed for ${record.tableName}/${record.recordId}',
          name: 'SyncEngine',
          error: e,
        );
        break;
      }
    }
  }
}
