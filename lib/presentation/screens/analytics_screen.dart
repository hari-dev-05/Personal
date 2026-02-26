import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habit_provider.dart';
import '../providers/food_provider.dart';
import '../../core/theme.dart';
import '../providers/app_mode_provider.dart';
import '../widgets/mode_toggle.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitAsync = ref.watch(habitProvider);
    final foodAsync = ref.watch(foodProvider);
    final mode = ref.watch(appModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Analytics', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(width: 12),
            const ModeToggle(),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mode == AppMode.habits) ...[
              _buildSectionTitle("Habit Consistency"),
              const SizedBox(height: 16),
              _buildHabitLineChart(context, habitAsync),
              const SizedBox(height: 24),
            ],
            if (mode == AppMode.food) ...[
              _buildSectionTitle("Daily Macro Trends"),
              const SizedBox(height: 16),
              _buildFoodBarChart(context, foodAsync),
              const SizedBox(height: 24),
            ],
            _buildSectionTitle("Monthly Overview"),
            const SizedBox(height: 16),
            _buildStreakGrid(context, mode),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildHabitLineChart(BuildContext context, AsyncValue<HabitState> habitAsync) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: habitAsync.when(
        data: (state) {
          // Mocking some data points for visual effect if empty
          return LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    const FlSpot(0, 3),
                    const FlSpot(2.6, 2),
                    const FlSpot(4.9, 5),
                    const FlSpot(6.8, 3.1),
                    const FlSpot(8, 4),
                    const FlSpot(9.5, 3),
                    const FlSpot(11, 4),
                  ],
                  isCurved: true,
                  color: AppTheme.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.primary.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text("Error loading chart")),
      ),
    );
  }

  Widget _buildFoodBarChart(BuildContext context, AsyncValue<FoodState> foodAsync) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 20,
          barTouchData: BarTouchData(enabled: false),
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: AppTheme.primary, width: 12)]),
            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: AppTheme.secondary, width: 12)]),
            BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: AppTheme.primary, width: 12)]),
            BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: AppTheme.accent, width: 12)]),
            BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 13, color: AppTheme.primary, width: 12)]),
            BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 10, color: AppTheme.primary, width: 12)]),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakGrid(BuildContext context, AppMode mode) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        if (mode == AppMode.habits) ...[
          _buildStatCard("Total Workouts", "24", Icons.fitness_center, Colors.blue),
          _buildStatCard("App Usage", "15d", Icons.access_time, Colors.purple),
          _buildStatCard("Best Streak", "12d", Icons.local_fire_department, Colors.red),
        ],
        if (mode == AppMode.food) ...[
          _buildStatCard("Avg Protein", "142g", Icons.restaurant, Colors.orange),
          _buildStatCard("Calorie Goal", "92%", Icons.track_changes, Colors.green),
          _buildStatCard("Food Variety", "12", Icons.extension, Colors.amber),
        ],
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
