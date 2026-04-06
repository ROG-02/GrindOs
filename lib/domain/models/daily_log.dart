// lib/domain/models/daily_log.dart

class DailyLog {
  const DailyLog({
    required this.id,
    required this.userId,
    required this.logDate,
    this.workoutComplete = false,
    this.freezeUsed = false,
    this.walkDone = false,
    this.dietLogged = false,
    this.moodScore,
    this.energyScore,
    this.readingDone = false,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final DateTime logDate;
  final bool workoutComplete;
  final bool freezeUsed;
  final bool walkDone;
  final bool dietLogged;
  final int? moodScore;
  final int? energyScore;
  final bool readingDone;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get moodLogged => moodScore != null;
  
  int get completedTaskCount {
    int count = 0;
    if (workoutComplete) count++;
    if (walkDone) count++;
    if (dietLogged) count++;
    if (moodLogged) count++;
    if (readingDone) count++;
    return count;
  }

  bool get allTasksComplete => completedTaskCount == 5;

  DailyLog copyWith({
    String? id,
    String? userId,
    DateTime? logDate,
    bool? workoutComplete,
    bool? freezeUsed,
    bool? walkDone,
    bool? dietLogged,
    int? moodScore,
    int? energyScore,
    bool? readingDone,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      logDate: logDate ?? this.logDate,
      workoutComplete: workoutComplete ?? this.workoutComplete,
      freezeUsed: freezeUsed ?? this.freezeUsed,
      walkDone: walkDone ?? this.walkDone,
      dietLogged: dietLogged ?? this.dietLogged,
      moodScore: moodScore ?? this.moodScore,
      energyScore: energyScore ?? this.energyScore,
      readingDone: readingDone ?? this.readingDone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory DailyLog.forToday(String userId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DailyLog(
      id: '',
      userId: userId,
      logDate: today,
      createdAt: now,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'log_date': logDate.toIso8601String().split('T').first,
      'workout_complete': workoutComplete,
      'freeze_used': freezeUsed,
      'walk_done': walkDone,
      'diet_logged': dietLogged,
      'mood_score': moodScore,
      'energy_score': energyScore,
      'reading_done': readingDone,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      logDate: DateTime.parse(json['log_date'] as String),
      workoutComplete: json['workout_complete'] as bool? ?? false,
      freezeUsed: json['freeze_used'] as bool? ?? false,
      walkDone: json['walk_done'] as bool? ?? false,
      dietLogged: json['diet_logged'] as bool? ?? false,
      moodScore: json['mood_score'] as int?,
      energyScore: json['energy_score'] as int?,
      readingDone: json['reading_done'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
