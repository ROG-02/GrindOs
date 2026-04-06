import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/data/local/database_provider.dart';
import 'package:grindos/services/sync_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  final database = ref.watch(databaseProvider);
  final supabase = Supabase.instance.client;

  final service = SyncService(database: database, supabase: supabase);
  ref.onDispose(service.dispose);
  return service;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.syncStatusStream;
});

class SyncController extends StateNotifier<AsyncValue<void>> {
  SyncController(this._service) : super(const AsyncValue.data(null));

  final SyncService _service;

  Future<void> syncAll() async {
    state = const AsyncValue.loading();
    try {
      await _service.syncAll();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> syncTable(String tableName) async {
    state = const AsyncValue.loading();
    try {
      await _service.syncTable(tableName);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> syncOnForeground() async {
    try {
      await _service.onAppForeground();
    } catch (_) {
      // Foreground sync is best-effort.
    }
  }
}

final syncControllerProvider =
    StateNotifierProvider<SyncController, AsyncValue<void>>((ref) {
  final service = ref.watch(syncServiceProvider);
  return SyncController(service);
});
