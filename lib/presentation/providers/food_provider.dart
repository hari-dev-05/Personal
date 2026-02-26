import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/food.dart';
import '../../data/models/food_log.dart';
import '../../data/models/goal.dart';
import 'repository_provider.dart';

class FoodState {
  final List<Food> foodDatabase;
  final List<FoodLog> selectedDayLogs;
  final DateTime selectedDate;
  final Goal? dailyGoal;
  final double currentProtein;
  final double currentCalories;
  final double currentFat;

  FoodState({
    required this.foodDatabase,
    required this.selectedDayLogs,
    required this.selectedDate,
    this.dailyGoal,
    this.currentProtein = 0,
    this.currentCalories = 0,
    this.currentFat = 0,
  });

  FoodState copyWith({
    List<Food>? foodDatabase,
    List<FoodLog>? selectedDayLogs,
    DateTime? selectedDate,
    Goal? dailyGoal,
    double? currentProtein,
    double? currentCalories,
    double? currentFat,
  }) {
    return FoodState(
      foodDatabase: foodDatabase ?? this.foodDatabase,
      selectedDayLogs: selectedDayLogs ?? this.selectedDayLogs,
      selectedDate: selectedDate ?? this.selectedDate,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      currentProtein: currentProtein ?? this.currentProtein,
      currentCalories: currentCalories ?? this.currentCalories,
      currentFat: currentFat ?? this.currentFat,
    );
  }
}

class FoodNotifier extends StateNotifier<AsyncValue<FoodState>> {
  final Ref ref;

  FoodNotifier(this.ref) : super(const AsyncValue.loading()) {
    _loadData();
  }

  Future<void> _loadData() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(foodRepositoryProvider);
      final today = _getToday();
      final db = await repo.getFoodDatabase();
      final logs = await repo.getDailyLogs(today);
      final goal = await repo.getGoal();
      
      final totalP = logs.fold<double>(0, (sum, item) => sum + item.totalProtein);
      final totalC = logs.fold<double>(0, (sum, item) => sum + item.totalCalories);
      final totalF = logs.fold<double>(0, (sum, item) => sum + (item.totalFat ?? 0));

      state = AsyncValue.data(FoodState(
        foodDatabase: db,
        selectedDayLogs: logs,
        selectedDate: today,
        dailyGoal: goal,
        currentProtein: totalP,
        currentCalories: totalC,
        currentFat: totalF,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  DateTime _getToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> setGoal({
    required double protein,
    required double calories,
    double? fat,
    required int duration,
  }) async {
    final repo = ref.read(foodRepositoryProvider);
    final goal = Goal(
      proteinGoal: protein,
      calorieGoal: calories,
      fatGoal: fat,
      durationInDays: duration,
      startDate: DateTime.now(),
    );
    await repo.updateGoal(goal);
    final current = state.value;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(dailyGoal: goal));
    }
  }

  Future<void> addFood({
    required String name,
    double? protein,
    double? calories,
    double? fat,
    required double servingSize,
    required String unit,
  }) async {
    final repo = ref.read(foodRepositoryProvider);

    final food = Food(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      protein: protein,
      calories: calories,
      fat: fat,
      servingSize: servingSize,
      unit: unit,
      createdAt: DateTime.now(),
    );
    await repo.addFood(food);
    await _loadData();
  }

  Future<void> logFoodWithAmount(Food food, double amount, String logUnit) async {
    final current = state.value;
    if (current == null) return;

    final repo = ref.read(foodRepositoryProvider);
    final today = _getToday();
    
    // Normalize both to a base unit for comparison
    // Base unit for g/kg is grams. For count is 1.
    double getBaseValue(double val, String u) {
      if (u == 'kg') return val * 1000;
      return val;
    }

    double masterBase = getBaseValue(food.servingSize, food.unit);
    if (masterBase == 0) return;
    
    double logBase = getBaseValue(amount, logUnit);

    double multiplier = logBase / masterBase;

    final pAmount = (food.protein ?? 0) * multiplier;
    final cAmount = (food.calories ?? 0) * multiplier;
    final fAmount = (food.fat ?? 0) * multiplier;

    final log = FoodLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: today,
      foodId: food.id,
      foodName: food.name,
      amount: amount,
      unit: logUnit,
      totalCalories: cAmount,
      totalProtein: pAmount,
      totalFat: fAmount,
    );
    await repo.addFoodLog(log);
    
    await _loadData();
  }

  Future<void> deleteLog(String id) async {
    final repo = ref.read(foodRepositoryProvider);
    await repo.deleteFoodLog(id);
    await _loadData();
  }

  Future<void> deleteFood(String id) async {
    await ref.read(foodRepositoryProvider).deleteFood(id);
    await _loadData();
  }
}

final foodProvider = StateNotifierProvider<FoodNotifier, AsyncValue<FoodState>>((ref) {
  return FoodNotifier(ref);
});
