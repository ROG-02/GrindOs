// lib/domain/models/workout_session.dart

enum SessionType {
  upperA('upper_a', 'UPPER A', 'Push: Chest Focus', 1),
  lowerA('lower_a', 'LOWER A', 'Quads Focus', 2),
  upperB('upper_b', 'UPPER B', 'Pull: Back Focus', 3),
  lowerB('lower_b', 'LOWER B', 'Posterior Chain', 4),
  upperC('upper_c', 'UPPER C', 'Shoulders Focus', 5),
  lowerC('lower_c', 'LOWER C', 'Glutes/Hams', 6),
  rest('rest', 'REST', 'Recovery Day', 7);

  const SessionType(this.id, this.shortName, this.description, this.dayOfWeek);

  final String id;
  final String shortName;
  final String description;
  final int dayOfWeek;

  String get fullName => '$shortName — $description';

  bool get isUpper => id.startsWith('upper');
  bool get isLower => id.startsWith('lower');
  bool get isRest => this == SessionType.rest;

  static SessionType forDayOfWeek(int weekday) {
    return SessionType.values.firstWhere(
      (s) => s.dayOfWeek == weekday,
      orElse: () => SessionType.rest,
    );
  }

  static SessionType fromId(String id) {
    return SessionType.values.firstWhere(
      (s) => s.id == id,
      orElse: () => SessionType.rest,
    );
  }
}

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.userId,
    required this.sessionDate,
    required this.sessionType,
    this.startedAt,
    this.completedAt,
    this.durationMins,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final DateTime sessionDate;
  final SessionType sessionType;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? durationMins;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isComplete => completedAt != null;

  WorkoutSession copyWith({
    String? id,
    String? userId,
    DateTime? sessionDate,
    SessionType? sessionType,
    DateTime? startedAt,
    DateTime? completedAt,
    int? durationMins,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sessionDate: sessionDate ?? this.sessionDate,
      sessionType: sessionType ?? this.sessionType,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      durationMins: durationMins ?? this.durationMins,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'session_date': sessionDate.toIso8601String().split('T').first,
      'session_type': sessionType.id,
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'duration_mins': durationMins,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sessionDate: DateTime.parse(json['session_date'] as String),
      sessionType: SessionType.fromId(json['session_type'] as String),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      durationMins: json['duration_mins'] as int?,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
