import 'package:hive/hive.dart';

part 'goal.g.dart';

@HiveType(typeId: 4)
class Goal extends HiveObject {
  @HiveField(0)
  late double proteinGoal;

  @HiveField(1)
  late double calorieGoal;

  @HiveField(2)
  late double? fatGoal;

  @HiveField(3)
  late int durationInDays;

  @HiveField(4)
  late DateTime startDate;

  Goal({
    required this.proteinGoal,
    required this.calorieGoal,
    this.fatGoal,
    required this.durationInDays,
    required this.startDate,
  });
}
