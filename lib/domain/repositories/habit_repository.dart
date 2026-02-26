import '../../data/models/habit.dart';
import '../../data/models/habit_log.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> addHabit(Habit habit);
  Future<void> deleteHabit(String id);
  Future<List<HabitLog>> getHabitLogs(DateTime month);
  Future<void> toggleHabitLog(String habitId, DateTime date, bool completed);
}
