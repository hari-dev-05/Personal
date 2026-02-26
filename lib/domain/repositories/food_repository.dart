import '../../data/models/food.dart';
import '../../data/models/food_log.dart';
import '../../data/models/goal.dart';

abstract class FoodRepository {
  Future<List<Food>> getFoodDatabase();
  Future<void> addFood(Food food);
  Future<void> deleteFood(String id);
  Future<List<FoodLog>> getDailyLogs(DateTime date);
  Future<void> addFoodLog(FoodLog log);
  Future<void> deleteFoodLog(String id);
  Future<Goal?> getGoal();
  Future<void> updateGoal(Goal goal);
}
