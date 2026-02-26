import 'package:hive/hive.dart';

part 'habit_log.g.dart';

@HiveType(typeId: 1)
class HabitLog extends HiveObject {
  @HiveField(0)
  late String habitId;

  @HiveField(1)
  late DateTime date; // We'll store only the date part YYYY-MM-DD

  @HiveField(2)
  late bool isCompleted;

  HabitLog({required this.habitId, required this.date, required this.isCompleted});
}
