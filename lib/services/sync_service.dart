// Drift migration note (not auto-applied):
// ALTER TABLE exercise_logs ADD COLUMN updated_at TEXT;
// Current local schema has exercise_logs.created_at only, so sync falls back to created_at for that table.

import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:grindos/data/local/app_database.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

enum SyncState {
  idle,
  syncing,
  success,
  error,
}

class SyncStatus {
  const SyncStatus({
    required this.state,
    required this.tableName,
    required this.message,
    required this.timestamp,
  });

  final SyncState state;
  final String tableName;
  final String message;
  final DateTime timestamp;
}

class SyncService {
  SyncService({
    required AppDatabase database,
    required SupabaseClient supabase,
  })  : _database = database,
        _supabase = supabase;

  final AppDatabase _database;
  final SupabaseClient _supabase;
  final Uuid _uuid = const Uuid();
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();

  static const List<String> _syncOrder = [
    'users',
    'streak_state',
    'workout_sessions',
    'exercise_logs',
    'daily_logs',
  ];

  final Map<String, DateTime> _lastSyncedAt = <String, DateTime>{};
  final Set<String> _dirtyTables = <String>{};

  Stream<SyncStatus> get syncStatusStream => _statusController.stream;

  String generateClientUuid() => _uuid.v4();

  Future<void> dispose() async {
    await _statusController.close();
  }

  Future<void> syncAll() async {
    for (final table in _syncOrder) {
      await syncTable(table);
    }
  }

  Future<void> syncTable(String tableName) async {
    if (!_syncOrder.contains(tableName)) {
      _emit(
        SyncState.error,
        tableName,
        'Unsupported table for sync',
      );
      return;
    }

    try {
      _emit(SyncState.syncing, tableName, 'Sync started');

      final localRows = await _readLocalRows(tableName);
      final remoteRows = await _readRemoteRows(
        tableName,
        since: _lastSyncedAt[tableName],
      );

      final localById = <String, Map<String, dynamic>>{};
      for (final row in localRows) {
        final id = _rowIdentity(tableName, row);
        if (id != null) {
          localById[id] = row;
        }
      }

      final remoteById = <String, Map<String, dynamic>>{};
      for (final row in remoteRows) {
        final id = _rowIdentity(tableName, row);
        if (id != null) {
          remoteById[id] = row;
        }
      }

      for (final remoteEntry in remoteById.entries) {
        final remoteRow = remoteEntry.value;
        final localRow = localById[remoteEntry.key];

        if (localRow == null) {
          await _upsertLocalRow(tableName, remoteRow);
          continue;
        }

        final remoteUpdatedAt = _rowUpdatedAt(tableName, remoteRow);
        final localUpdatedAt = _rowUpdatedAt(tableName, localRow);

        if (remoteUpdatedAt.isAfter(localUpdatedAt)) {
          await _upsertLocalRow(tableName, remoteRow);
        } else if (localUpdatedAt.isAfter(remoteUpdatedAt)) {
          await _upsertRemoteRow(tableName, localRow);
        }
      }

      for (final localEntry in localById.entries) {
        if (!remoteById.containsKey(localEntry.key)) {
          await _upsertRemoteRow(tableName, localEntry.value);
        }
      }

      _lastSyncedAt[tableName] = DateTime.now();
      _dirtyTables.remove(tableName);
      _emit(SyncState.success, tableName, 'Sync complete');
    } catch (error) {
      _emit(SyncState.error, tableName, 'Sync failed: $error');
    }
  }

  Future<void> writeLocalThenRemote({
    required String tableName,
    required Map<String, dynamic> row,
  }) async {
    final normalized = Map<String, dynamic>.from(row);
    normalized['id'] ??= generateClientUuid();

    await _upsertLocalRow(tableName, normalized);
    _dirtyTables.add(tableName);

    unawaited(
      _upsertRemoteRow(tableName, normalized).catchError((_) {
        // Fire-and-forget upsert intentionally swallows remote errors.
      }),
    );
  }

  Future<void> onAppForeground() async {
    final changed = await _tablesModifiedSinceLastSync();
    if (changed.isEmpty) {
      return;
    }

    for (final table in _syncOrder) {
      if (changed.contains(table)) {
        await syncTable(table);
      }
    }
  }

  Future<Set<String>> _tablesModifiedSinceLastSync() async {
    final changed = <String>{}..addAll(_dirtyTables);

    for (final table in _syncOrder) {
      final latestLocal = await _latestLocalMutation(table);
      final lastSync = _lastSyncedAt[table];
      if (latestLocal != null &&
          (lastSync == null || latestLocal.isAfter(lastSync))) {
        changed.add(table);
      }
    }

    return changed;
  }

  Future<DateTime?> _latestLocalMutation(String tableName) async {
    final column = tableName == 'exercise_logs' ? 'created_at' : 'updated_at';
    final rows = await _database
        .customSelect(
          'SELECT MAX($column) AS max_updated FROM $tableName',
        )
        .get();

    if (rows.isEmpty) {
      return null;
    }

    final value = rows.first.data['max_updated'];
    return _toDateTime(value);
  }

  Future<List<Map<String, dynamic>>> _readLocalRows(String tableName) async {
    final rows = await _database.customSelect('SELECT * FROM $tableName').get();
    return rows.map((row) => Map<String, dynamic>.from(row.data)).toList();
  }

  Future<List<Map<String, dynamic>>> _readRemoteRows(
    String tableName, {
    DateTime? since,
  }) async {
    final compareColumn =
        tableName == 'exercise_logs' ? 'created_at' : 'updated_at';
    dynamic query = _supabase.from(tableName).select();

    if (since != null) {
      query = query.gte(compareColumn, since.toIso8601String());
    }

    final response = await query;
    if (response is! List) {
      return <Map<String, dynamic>>[];
    }

    return response
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(growable: false);
  }

  Future<void> _upsertRemoteRow(
    String tableName,
    Map<String, dynamic> row,
  ) async {
    final payload = _remotePayloadForTable(tableName, row);
    if (payload.isEmpty) {
      return;
    }
    await _supabase.from(tableName).upsert(payload);
  }

  Future<void> _upsertLocalRow(
    String tableName,
    Map<String, dynamic> row,
  ) async {
    switch (tableName) {
      case 'users':
        await _upsertLocalUser(row);
        return;
      case 'streak_state':
        await _upsertLocalStreak(row);
        return;
      case 'workout_sessions':
        await _upsertLocalWorkoutSession(row);
        return;
      case 'exercise_logs':
        await _upsertLocalExerciseLog(row);
        return;
      case 'daily_logs':
        await _upsertLocalDailyLog(row);
        return;
      default:
        return;
    }
  }

  Future<void> _upsertLocalUser(Map<String, dynamic> row) async {
    final id = _asString(row['id']);
    if (id == null) return;

    final existing = await _database.getUserById(id);

    await _database.into(_database.users).insertOnConflictUpdate(
          UsersCompanion(
            id: drift.Value(id),
            displayName: drift.Value(
              _asString(row['display_name']) ?? existing?.displayName,
            ),
            xpTotal: drift.Value(
              _asInt(row['xp_total']) ?? existing?.xpTotal ?? 0,
            ),
            level: drift.Value(
              _asInt(row['level']) ?? existing?.level ?? 1,
            ),
            freezeCredits: drift.Value(
              _asInt(row['freeze_credits']) ?? existing?.freezeCredits ?? 3,
            ),
            analysisCache: drift.Value(
              _asString(row['analysis_cache']) ?? existing?.analysisCache,
            ),
            lastAnalyzedAt: drift.Value(
              _toDateTime(row['last_analyzed_at']) ?? existing?.lastAnalyzedAt,
            ),
            createdAt: drift.Value(
              _toDateTime(row['created_at']) ??
                  existing?.createdAt ??
                  DateTime.now(),
            ),
            updatedAt: drift.Value(
              _toDateTime(row['updated_at']) ?? DateTime.now(),
            ),
          ),
        );
  }

  Future<void> _upsertLocalStreak(Map<String, dynamic> row) async {
    final userId = _asString(row['user_id']) ?? _asString(row['id']);
    if (userId == null) return;

    final existing = await _database.getStreakState(userId);

    await _database.into(_database.streakState).insertOnConflictUpdate(
          StreakStateCompanion(
            userId: drift.Value(userId),
            currentStreak: drift.Value(
              _asInt(row['current_streak']) ?? existing?.currentStreak ?? 0,
            ),
            longestStreak: drift.Value(
              _asInt(row['longest_streak']) ?? existing?.longestStreak ?? 0,
            ),
            lastLogDate: drift.Value(
              _toDateTime(row['last_log_date']) ??
                  _toDateTime(row['last_gym_date']) ??
                  existing?.lastLogDate,
            ),
            freezeUsedToday: drift.Value(
              _asBool(row['freeze_used_today']) ??
                  existing?.freezeUsedToday ??
                  false,
            ),
            updatedAt: drift.Value(
              _toDateTime(row['updated_at']) ?? DateTime.now(),
            ),
          ),
        );
  }

  Future<void> _upsertLocalWorkoutSession(Map<String, dynamic> row) async {
    final id = _asString(row['id']);
    final userId = _asString(row['user_id']);
    if (id == null || userId == null) return;

    await _database.into(_database.workoutSessions).insertOnConflictUpdate(
          WorkoutSessionsCompanion(
            id: drift.Value(id),
            userId: drift.Value(userId),
            sessionType: drift.Value(
              _asString(row['session_type']) ?? 'upper_a',
            ),
            sessionDate: drift.Value(
              _toDateTime(row['session_date']) ?? DateTime.now(),
            ),
            startedAt: drift.Value(_toDateTime(row['started_at'])),
            completedAt: drift.Value(_toDateTime(row['completed_at'])),
            durationMins: drift.Value(_asInt(row['duration_mins'])),
            notes: drift.Value(_asString(row['notes']) ?? ''),
            createdAt: drift.Value(
              _toDateTime(row['created_at']) ?? DateTime.now(),
            ),
            updatedAt: drift.Value(
              _toDateTime(row['updated_at']) ?? DateTime.now(),
            ),
          ),
        );
  }

  Future<void> _upsertLocalExerciseLog(Map<String, dynamic> row) async {
    final id = _asString(row['id']);
    final sessionId = _asString(row['session_id']);
    final userId = _asString(row['user_id']);
    if (id == null || sessionId == null || userId == null) return;

    await _database.into(_database.exerciseLogs).insertOnConflictUpdate(
          ExerciseLogsCompanion(
            id: drift.Value(id),
            sessionId: drift.Value(sessionId),
            userId: drift.Value(userId),
            exerciseName:
                drift.Value(_asString(row['exercise_name']) ?? 'Exercise'),
            setNumber: drift.Value(_asInt(row['set_number']) ?? 1),
            reps: drift.Value(_asInt(row['reps'])),
            weightKg: drift.Value(_asDouble(row['weight_kg'])),
            rpe: drift.Value(_asInt(row['rpe'])),
            createdAt: drift.Value(
              _toDateTime(row['created_at']) ?? DateTime.now(),
            ),
          ),
        );
  }

  Future<void> _upsertLocalDailyLog(Map<String, dynamic> row) async {
    final id = _asString(row['id']);
    final userId = _asString(row['user_id']);
    if (id == null || userId == null) return;

    await _database.into(_database.dailyLogs).insertOnConflictUpdate(
          DailyLogsCompanion(
            id: drift.Value(id),
            userId: drift.Value(userId),
            logDate: drift.Value(
              _toDateTime(row['log_date']) ?? DateTime.now(),
            ),
            workoutComplete:
                drift.Value(_asBool(row['workout_complete']) ?? false),
            walkDone: drift.Value(_asBool(row['walk_done']) ?? false),
            dietLogged: drift.Value(_asBool(row['diet_logged']) ?? false),
            moodScore: drift.Value(_asInt(row['mood_score'])),
            energyScore: drift.Value(_asInt(row['energy_score'])),
            readingDone: drift.Value(_asBool(row['reading_done']) ?? false),
            xpEarned: drift.Value(_asInt(row['xp_earned']) ?? 0),
            createdAt: drift.Value(
              _toDateTime(row['created_at']) ?? DateTime.now(),
            ),
            updatedAt: drift.Value(
              _toDateTime(row['updated_at']) ?? DateTime.now(),
            ),
          ),
        );
  }

  Map<String, dynamic> _remotePayloadForTable(
    String tableName,
    Map<String, dynamic> row,
  ) {
    final payload = <String, dynamic>{};

    switch (tableName) {
      case 'users':
        payload['id'] = row['id'];
        payload['display_name'] = row['display_name'];
        payload['last_analyzed_at'] = _toIsoString(row['last_analyzed_at']);
        payload['created_at'] = _toIsoString(row['created_at']);
        payload['updated_at'] =
            _toIsoString(row['updated_at']) ?? DateTime.now().toIso8601String();
        break;
      case 'streak_state':
        payload['user_id'] = row['user_id'] ?? row['id'];
        payload['current_streak'] = row['current_streak'] ?? 0;
        payload['longest_streak'] = row['longest_streak'] ?? 0;
        payload['last_gym_date'] =
            _toIsoDateString(row['last_log_date'] ?? row['last_gym_date']);
        payload['updated_at'] =
            _toIsoString(row['updated_at']) ?? DateTime.now().toIso8601String();
        break;
      case 'workout_sessions':
        payload['id'] = row['id'];
        payload['user_id'] = row['user_id'];
        payload['session_type'] = row['session_type'];
        payload['session_date'] = _toIsoDateString(row['session_date']);
        payload['started_at'] = _toIsoString(row['started_at']);
        payload['completed_at'] = _toIsoString(row['completed_at']);
        payload['duration_mins'] = row['duration_mins'];
        payload['notes'] = row['notes'] ?? '';
        payload['created_at'] = _toIsoString(row['created_at']);
        payload['updated_at'] =
            _toIsoString(row['updated_at']) ?? DateTime.now().toIso8601String();
        break;
      case 'exercise_logs':
        payload['id'] = row['id'];
        payload['session_id'] = row['session_id'];
        payload['user_id'] = row['user_id'];
        payload['exercise_name'] = row['exercise_name'];
        payload['set_number'] = row['set_number'];
        payload['reps'] = row['reps'];
        payload['weight_kg'] = row['weight_kg'];
        payload['rpe'] = row['rpe'];
        payload['created_at'] =
            _toIsoString(row['created_at']) ?? DateTime.now().toIso8601String();
        break;
      case 'daily_logs':
        payload['id'] = row['id'];
        payload['user_id'] = row['user_id'];
        payload['log_date'] = _toIsoDateString(row['log_date']);
        payload['workout_complete'] = row['workout_complete'] ?? false;
        payload['walk_done'] = row['walk_done'] ?? false;
        payload['diet_logged'] = row['diet_logged'] ?? false;
        payload['mood_score'] = row['mood_score'];
        payload['energy_score'] = row['energy_score'];
        payload['freeze_used'] = row['freeze_used'] ?? false;
        payload['notes'] = row['notes'] ?? '';
        payload['created_at'] = _toIsoString(row['created_at']);
        payload['updated_at'] =
            _toIsoString(row['updated_at']) ?? DateTime.now().toIso8601String();
        break;
      default:
        return const <String, dynamic>{};
    }

    payload.removeWhere((key, value) => value == null);
    return payload;
  }

  String? _rowIdentity(String tableName, Map<String, dynamic> row) {
    if (tableName == 'streak_state') {
      return _asString(row['user_id']) ?? _asString(row['id']);
    }
    return _asString(row['id']);
  }

  DateTime _rowUpdatedAt(String tableName, Map<String, dynamic> row) {
    final key = tableName == 'exercise_logs' ? 'created_at' : 'updated_at';
    return _toDateTime(row[key]) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  String? _asString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  bool? _asBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final raw = value.toString().toLowerCase();
    if (raw == 'true' || raw == '1') return true;
    if (raw == 'false' || raw == '0') return false;
    return null;
  }

  DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    final parsed = DateTime.tryParse(value.toString());
    if (parsed != null) return parsed;

    final asInt = int.tryParse(value.toString());
    if (asInt != null) {
      return DateTime.fromMillisecondsSinceEpoch(asInt);
    }

    return null;
  }

  String? _toIsoString(dynamic value) {
    final dt = _toDateTime(value);
    return dt?.toIso8601String();
  }

  String? _toIsoDateString(dynamic value) {
    final dt = _toDateTime(value);
    if (dt == null) return null;
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  void _emit(SyncState state, String table, String message) {
    _statusController.add(
      SyncStatus(
        state: state,
        tableName: table,
        message: message,
        timestamp: DateTime.now(),
      ),
    );
  }
}
