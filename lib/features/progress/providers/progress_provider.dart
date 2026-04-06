// lib/features/progress/providers/progress_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DayStatus { complete, missed, future, sunday }

class DayHeatmapCell {
  const DayHeatmapCell({required this.date, required this.status});

  final DateTime date;
  final DayStatus status;
}

class StrengthPoint {
  const StrengthPoint({required this.date, required this.weightKg});

  final DateTime date;
  final double weightKg;
}

class ProgressPhotoItem {
  const ProgressPhotoItem({
    required this.id,
    required this.date,
    required this.storagePath,
  });

  final String id;
  final DateTime date;
  final String storagePath;
}

class ProgressState {
  const ProgressState({
    required this.heatmapCells,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalSessions,
    required this.exerciseSeries,
    required this.selectedExercise,
    required this.photos,
  });

  final List<DayHeatmapCell> heatmapCells;
  final int currentStreak;
  final int longestStreak;
  final int totalSessions;
  final Map<String, List<StrengthPoint>> exerciseSeries;
  final String selectedExercise;
  final List<ProgressPhotoItem> photos;

  List<String> get exercises => exerciseSeries.keys.toList(growable: false);

  List<StrengthPoint> get selectedSeries =>
      exerciseSeries[selectedExercise] ?? const <StrengthPoint>[];

  ProgressState copyWith({
    List<DayHeatmapCell>? heatmapCells,
    int? currentStreak,
    int? longestStreak,
    int? totalSessions,
    Map<String, List<StrengthPoint>>? exerciseSeries,
    String? selectedExercise,
    List<ProgressPhotoItem>? photos,
  }) {
    return ProgressState(
      heatmapCells: heatmapCells ?? this.heatmapCells,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalSessions: totalSessions ?? this.totalSessions,
      exerciseSeries: exerciseSeries ?? this.exerciseSeries,
      selectedExercise: selectedExercise ?? this.selectedExercise,
      photos: photos ?? this.photos,
    );
  }
}

class ProgressController extends StateNotifier<AsyncValue<ProgressState>> {
  ProgressController() : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    final today = DateTime.now();
    final startDate = today.subtract(const Duration(days: 83));
    final cells = <DayHeatmapCell>[];

    for (var i = 0; i < 84; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      final status = _generateStatus(date, today);
      cells.add(DayHeatmapCell(date: date, status: status));
    }

    final exerciseSeries = <String, List<StrengthPoint>>{
      'Incline Dumbbell Press': _seriesForExercise(startDate, 28, 22, 0.45),
      'Barbell Deadlift': _seriesForExercise(startDate, 28, 60, 1.1),
      'High Bar Back Squat': _seriesForExercise(startDate, 28, 45, 0.9),
    };

    state = AsyncValue.data(
      ProgressState(
        heatmapCells: cells,
        currentStreak: 9,
        longestStreak: 23,
        totalSessions: cells
            .where((cell) => cell.status == DayStatus.complete)
            .length,
        exerciseSeries: exerciseSeries,
        selectedExercise: 'Incline Dumbbell Press',
        photos: const <ProgressPhotoItem>[],
      ),
    );
  }

  void selectExercise(String exercise) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncValue.data(current.copyWith(selectedExercise: exercise));
  }

  void setPhotos(List<ProgressPhotoItem> photos) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncValue.data(current.copyWith(photos: photos));
  }

  static DayStatus _generateStatus(DateTime date, DateTime today) {
    if (date.isAfter(today)) {
      return DayStatus.future;
    }
    if (date.weekday == DateTime.sunday) {
      return DayStatus.sunday;
    }
    final daysAgo = today.difference(date).inDays;
    if (daysAgo % 5 == 0) {
      return DayStatus.missed;
    }
    return DayStatus.complete;
  }

  static List<StrengthPoint> _seriesForExercise(
    DateTime start,
    int entries,
    double base,
    double increment,
  ) {
    final points = <StrengthPoint>[];
    for (var i = 0; i < entries; i++) {
      points.add(
        StrengthPoint(
          date: DateTime(start.year, start.month, start.day + (i * 3)),
          weightKg: base + (increment * i),
        ),
      );
    }
    return points;
  }
}

final progressProvider =
    StateNotifierProvider<ProgressController, AsyncValue<ProgressState>>(
      (ref) => ProgressController(),
    );
