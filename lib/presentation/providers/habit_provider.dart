import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_log.dart';
import 'repository_provider.dart';

class HabitState {
  final List<Habit> habits;
  final List<HabitLog> logs;
  final DateTime selectedMonth;

  HabitState({
    required this.habits,
    required this.logs,
    required this.selectedMonth,
  });

  HabitState copyWith({
    List<Habit>? habits,
    List<HabitLog>? logs,
    DateTime? selectedMonth,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      logs: logs ?? this.logs,
      selectedMonth: selectedMonth ?? this.selectedMonth,
    );
  }
}

class HabitNotifier extends StateNotifier<AsyncValue<HabitState>> {
  final Ref ref;

  HabitNotifier(this.ref) : super(const AsyncValue.loading()) {
    _loadData();
  }

  Future<void> _loadData() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(habitRepositoryProvider);
      final month = DateTime.now();
      final habits = await repo.getHabits();
      final logs = await repo.getHabitLogs(month);
      state = AsyncValue.data(HabitState(
        habits: habits,
        logs: logs,
        selectedMonth: month,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> changeMonth(DateTime month) async {
    final currentData = state.value;
    if (currentData == null) return;
    
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(habitRepositoryProvider);
      final logs = await repo.getHabitLogs(month);
      state = AsyncValue.data(currentData.copyWith(
        logs: logs,
        selectedMonth: month,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addHabit(String name) async {
    final repo = ref.read(habitRepositoryProvider);
    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
    );
    await repo.addHabit(habit);
    await _loadData();
  }

  Future<void> toggleHabit(String habitId, DateTime date, bool completed) async {
    final repo = ref.read(habitRepositoryProvider);
    await repo.toggleHabitLog(habitId, date, completed);
    // Reload only logs for efficiency or just reload all
    final currentData = state.value;
    if (currentData != null) {
      final logs = await repo.getHabitLogs(currentData.selectedMonth);
      state = AsyncValue.data(currentData.copyWith(logs: logs));
    }
  }

  Future<void> deleteHabit(String id) async {
    await ref.read(habitRepositoryProvider).deleteHabit(id);
    await _loadData();
  }

  int calculateStreak(String habitId, List<HabitLog> logs) {
    final habitLogs = logs
        .where((l) => l.habitId == habitId && l.isCompleted)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    if (habitLogs.isEmpty) return 0;

    int streak = 0;
    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);

    final lastLogDate = DateTime(habitLogs.first.date.year, habitLogs.first.date.month, habitLogs.first.date.day);
    if (checkDate.difference(lastLogDate).inDays > 1) return 0;

    for (var log in habitLogs) {
      final logDate = DateTime(log.date.year, log.date.month, log.date.day);
      if (checkDate.difference(logDate).inDays == 0) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (checkDate.difference(logDate).inDays > 0) {
        // Handle cases where checkDate is ahead of logDate
        if (logDate.isBefore(checkDate)) break;
      }
    }
    return streak;
  }
}

final habitProvider = StateNotifierProvider<HabitNotifier, AsyncValue<HabitState>>((ref) {
  return HabitNotifier(ref);
});
