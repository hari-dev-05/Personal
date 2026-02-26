import 'package:hive/hive.dart';

part 'food_log.g.dart';

@HiveType(typeId: 3)
class FoodLog extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late String foodId;

  @HiveField(3)
  late String foodName;

  @HiveField(4)
  late double amount; // quantity logged

  @HiveField(5)
  late String unit; // unit logged (g, kg, count)

  @HiveField(6)
  late double totalCalories;

  @HiveField(7)
  late double totalProtein;

  @HiveField(8)
  late double? totalFat;

  FoodLog({
    required this.id,
    required this.date,
    required this.foodId,
    required this.foodName,
    required this.amount,
    required this.unit,
    required this.totalCalories,
    required this.totalProtein,
    this.totalFat,
  });
}
