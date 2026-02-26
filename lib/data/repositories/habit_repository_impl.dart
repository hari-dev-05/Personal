import 'package:hive/hive.dart';
import '../../domain/repositories/habit_repository.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class HabitRepositoryImpl implements HabitRepository {
  final Box<Habit> habitBox;
  final Box<HabitLog> logBox;

  HabitRepositoryImpl(this.habitBox, this.logBox);

  @override
  Future<List<Habit>> getHabits() async {
    return habitBox.values.toList();
  }

  @override
  Future<void> addHabit(Habit habit) async {
    await habitBox.put(habit.id, habit);
  }

  @override
  Future<void> deleteHabit(String id) async {
    await habitBox.delete(id);
    // Also cleanup logs
    final logsToDelete = logBox.values.where((log) => log.habitId == id).toList();
    for (var log in logsToDelete) {
      await log.delete();
    }
  }

  @override
  Future<List<HabitLog>> getHabitLogs(DateTime month) async {
    return logBox.values.where((log) => 
      log.date.year == month.year && log.date.month == month.month
    ).toList();
  }

  @override
  Future<void> toggleHabitLog(String habitId, DateTime date, bool completed) async {
    final dateKey = "${habitId}_${date.year}_${date.month}_${date.day}";
    if (completed) {
      final log = HabitLog(habitId: habitId, date: date, isCompleted: true);
      await logBox.put(dateKey, log);
    } else {
      await logBox.delete(dateKey);
    }
  }
}
