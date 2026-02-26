import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme.dart';
import 'data/models/habit.dart';
import 'data/models/habit_log.dart';
import 'data/models/food.dart';
import 'data/models/food_log.dart';
import 'data/models/goal.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  // Registering adapters (we'll run build_runner after this again to be sure)
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(HabitLogAdapter());
  Hive.registerAdapter(FoodAdapter());
  Hive.registerAdapter(FoodLogAdapter());
  Hive.registerAdapter(GoalAdapter());
  
  // Helper to open boxes safely
  Future<void> openBoxes() async {
    await Hive.openBox<Habit>('habits');
    await Hive.openBox<HabitLog>('habit_logs');
    await Hive.openBox<Food>('food_db');
    await Hive.openBox<FoodLog>('food_logs');
    await Hive.openBox<Goal>('goals');
  }

  try {
    await openBoxes();
  } catch (e) {
    debugPrint('Hive initialization error: $e');
    // If opening fails, it's likely a schema change. Wipe problematic boxes.
    try {
      await Hive.deleteBoxFromDisk('food_db');
      await Hive.deleteBoxFromDisk('food_logs');
      await Hive.deleteBoxFromDisk('goals');
      await openBoxes();
    } catch (e2) {
      debugPrint('Critical Hive failure: $e2');
      // Last resort: wipe everything
      await Hive.deleteFromDisk();
      await openBoxes();
    }
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness & Habit Tracker',
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
