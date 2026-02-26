import 'package:hive/hive.dart';

part 'food.g.dart';

@HiveType(typeId: 2)
class Food extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late double? protein;

  @HiveField(3)
  late double? calories;

  @HiveField(4)
  late double? fat;

  @HiveField(5)
  late double servingSize; 

  @HiveField(6)
  late String unit; // 'g', 'kg', 'count'

  @HiveField(7)
  late DateTime createdAt;

  Food({
    required this.id,
    required this.name,
    this.protein,
    this.calories,
    this.fat,
    required this.servingSize,
    required this.unit,
    required this.createdAt,
  });
}
