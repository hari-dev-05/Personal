import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_grid.dart';
import '../widgets/mode_toggle.dart';
import '../../core/theme.dart';

class HabitScreen extends ConsumerWidget {
  const HabitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitAsync = ref.watch(habitProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Consistency', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(width: 12),
            const ModeToggle(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddHabitDialog(context, ref),
          ),
        ],
      ),
      body: habitAsync.when(
        data: (state) {
          return Column(
            children: [
              _buildMonthSelector(context, ref, state.selectedMonth),
              Expanded(
                child: state.habits.isEmpty
                    ? const Center(child: Text("Add your first habit!"))
                    : HabitMatrix(
                        habits: state.habits,
                        logs: state.logs,
                        selectedMonth: state.selectedMonth,
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildMonthSelector(BuildContext context, WidgetRef ref, DateTime selected) {
    final months = List.generate(12, (index) => DateTime(selected.year, index + 1));
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat('MMMM yyyy').format(selected),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          DropdownButton<DateTime>(
            value: months.firstWhere((m) => m.month == selected.month),
            dropdownColor: AppTheme.surface,
            underline: const SizedBox(),
            items: months.map((m) {
              return DropdownMenuItem(
                value: m,
                child: Text(DateFormat('MMM').format(m)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                ref.read(habitProvider.notifier).changeMonth(val);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddHabitDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Habit name...'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref.read(habitProvider.notifier).addHabit(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
