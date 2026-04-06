// lib/data/local/database_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grindos/data/local/app_database.dart';

/// Global database provider - single instance across the app
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();

  ref.onDispose(() {
    db.close();
  });

  return db;
});

/// Centralized user ID provider.
/// 
/// Attempts to get the current user from Supabase auth.
/// Falls back to a hardcoded development user ID if not authenticated.
/// In production, this should enforce authentication.
final currentUserIdProvider = Provider<String>((ref) {
  try {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      return user.id;
    }
  } catch (_) {
    // Supabase not initialized or auth error; continue with local fallback.
  }
  
  // Development fallback - remove in production
  return 'dev-user-local';
});
