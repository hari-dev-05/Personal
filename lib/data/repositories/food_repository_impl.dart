import 'package:hive/hive.dart';
import '../../domain/repositories/food_repository.dart';
import '../models/food.dart';
import '../models/food_log.dart';
import '../models/goal.dart';

class FoodRepositoryImpl implements FoodRepository {
  final Box<Food> foodBox;
  final Box<FoodLog> logBox;
  final Box<Goal> goalBox;

  FoodRepositoryImpl(this.foodBox, this.logBox, this.goalBox);

  @override
  Future<List<Food>> getFoodDatabase() async {
    return foodBox.values.toList();
  }

  @override
  Future<void> addFood(Food food) async {
    await foodBox.put(food.id, food);
  }

  @override
  Future<void> deleteFood(String id) async {
    await foodBox.delete(id);
  }

  @override
  Future<List<FoodLog>> getDailyLogs(DateTime date) async {
    return logBox.values.where((log) => 
      log.date.year == date.year && 
      log.date.month == date.month && 
      log.date.day == date.day
    ).toList();
  }

  @override
  Future<void> addFoodLog(FoodLog log) async {
    await logBox.put(log.id, log);
  }

  @override
  Future<void> deleteFoodLog(String id) async {
    await logBox.delete(id);
  }

  @override
  Future<Goal?> getGoal() async {
    if (goalBox.isEmpty) return null;
    return goalBox.get('daily_goal');
  }

  @override
  Future<void> updateGoal(Goal goal) async {
    await goalBox.put('daily_goal', goal);
  }
}
