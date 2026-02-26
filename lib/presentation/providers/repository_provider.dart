import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../data/models/food.dart';
import '../../data/models/food_log.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_log.dart';
import '../../data/models/goal.dart';
import '../../data/repositories/food_repository_impl.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../domain/repositories/food_repository.dart';
import '../../domain/repositories/habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  final habitBox = Hive.box<Habit>('habits');
  final logBox = Hive.box<HabitLog>('habit_logs');
  return HabitRepositoryImpl(habitBox, logBox);
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final foodBox = Hive.box<Food>('food_db');
  final logBox = Hive.box<FoodLog>('food_logs');
  final goalBox = Hive.box<Goal>('goals');
  return FoodRepositoryImpl(foodBox, logBox, goalBox);
});
