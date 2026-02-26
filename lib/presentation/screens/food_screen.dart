import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/food_provider.dart';
import '../../data/models/food.dart';
import '../../data/models/food_log.dart';
import '../../data/models/goal.dart';
import '../../core/theme.dart';
import '../widgets/mode_toggle.dart';

class FoodScreen extends ConsumerStatefulWidget {
  const FoodScreen({super.key});

  @override
  ConsumerState<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends ConsumerState<FoodScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foodAsync = ref.watch(foodProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Nutrition', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(width: 12),
            const ModeToggle(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showGoalSettingsDialog(context, ref),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: AppTheme.textMuted,
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Library'),
          ],
        ),
      ),
      body: foodAsync.when(
        data: (state) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildDailyView(state),
              _buildLibraryView(state),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text("Error: $e")),
      ),
    );
  }

  Widget _buildDailyView(FoodState state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgressDashboard(context, state),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Text('Add Food', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          _buildFoodGrid(state.foodDatabase),
          const SizedBox(height: 24),
          _buildHistorySection(state.selectedDayLogs),
          const SizedBox(height: 100), // Space for bottom bar
        ],
      ),
    );
  }

  Widget _buildLibraryView(FoodState state) {
    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: state.foodDatabase.length,
          itemBuilder: (context, index) {
            final food = state.foodDatabase[index];
            return _buildLibraryFoodCard(food);
          },
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: FloatingActionButton.extended(
            onPressed: () => _showAddFoodToLibraryDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Food'),
            backgroundColor: AppTheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildLibraryFoodCard(Food food) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(food.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  '${food.servingSize.toInt()}${food.unit} → ${(food.protein ?? 0).toStringAsFixed(1)}g P • ${(food.calories ?? 0).toInt()} kcal',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
                if (food.fat != null)
                  Text(
                    '${food.fat?.toStringAsFixed(1) ?? "0"}g Fat',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
            onPressed: () => ref.read(foodProvider.notifier).deleteFood(food.id),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodGrid(List<Food> database) {
    if (database.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('No food in library. Go to Library to add some!', style: TextStyle(color: AppTheme.textMuted)),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: database.length,
      itemBuilder: (context, index) {
        final food = database[index];
        return GestureDetector(
          onTap: () => _showQuantityModal(food),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(food.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Text('${(food.protein ?? 0).toStringAsFixed(1)}g Prot', style: const TextStyle(color: AppTheme.secondary, fontSize: 11)),
                Text('${(food.calories ?? 0).toInt()} kcal', style: const TextStyle(color: AppTheme.accent, fontSize: 11)),
                Text('${food.servingSize.toInt()}${food.unit}', style: const TextStyle(color: Colors.white24, fontSize: 10)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressDashboard(BuildContext context, FoodState state) {
    final goal = state.dailyGoal;
    final todayStr = _formatDate(DateTime.now());
    final consumedProtein = state.currentProtein;
    final consumedCal = state.currentCalories;

    if (goal == null) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
             const Row(
              children: [
                Icon(Icons.calendar_today, color: AppTheme.primary, size: 16),
                SizedBox(width: 8),
                Text('Today', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('No Daily Goal Set', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Set your targets to track progress effectively.', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          ],
        ),
      );
    }

    final proteinProgress = goal.proteinGoal > 0 ? (consumedProtein / goal.proteinGoal).clamp(0.0, 1.0) : 0.0;
    final calorieProgress = goal.calorieGoal > 0 ? (consumedCal / goal.calorieGoal).clamp(0.0, 1.0) : 0.0;
    final proteinRemaining = (goal.proteinGoal - consumedProtein).clamp(0.0, goal.proteinGoal);
    final calorieRemaining = (goal.calorieGoal - consumedCal).clamp(0.0, goal.calorieGoal);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: AppTheme.primary, size: 14),
                      const SizedBox(width: 6),
                      Text('Today: $todayStr', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('🎯 Goal: ${goal.proteinGoal.toInt()}g Protein • ${goal.calorieGoal.toInt()} kcal', 
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              if (consumedProtein >= goal.proteinGoal && consumedCal >= goal.calorieGoal)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: const Text('Goal Achieved 🎯', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _buildProgressBar('Protein', consumedProtein, goal.proteinGoal, AppTheme.secondary, proteinProgress, '${proteinRemaining.toStringAsFixed(1)}g left'),
          const SizedBox(height: 16),
          _buildProgressBar('Calories', consumedCal, goal.calorieGoal, AppTheme.accent, calorieProgress, '${calorieRemaining.toStringAsFixed(0)} kcal left'),
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, double taken, double target, Color color, double progress, String remaining) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            Text('${taken.toStringAsFixed(0)} / ${target.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.background,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 10,
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(remaining, style: TextStyle(color: color.withOpacity(0.8), fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildHistorySection(List<FoodLog> logs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text('Today\'s History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        if (logs.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No food logged today', style: TextStyle(color: AppTheme.textMuted)),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: logs.length,
            itemBuilder: (context, index) => _buildLogTile(logs[index]),
          ),
      ],
    );
  }

  Widget _buildLogTile(FoodLog log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.restaurant, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.foodName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text("${log.amount.toInt()}${log.unit} • ${log.totalCalories.toStringAsFixed(0)} kcal", style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("+${log.totalProtein.toStringAsFixed(1)}g P", style: const TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => ref.read(foodProvider.notifier).deleteLog(log.id),
                child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showQuantityModal(Food food) {
    final controller = TextEditingController();
    String selectedUnit = food.unit;
    double calculatedProtein = 0;
    double calculatedCalories = 0;

    void updateCalculation(String value) {
      final qty = double.tryParse(value) ?? 0;
      
      double getBaseValue(double val, String u) {
        if (u == 'kg') return val * 1000;
        return val;
      }

      double masterBase = getBaseValue(food.servingSize, food.unit);
      double logBase = getBaseValue(qty, selectedUnit);

      double multiplier = logBase / masterBase;

      calculatedProtein = (food.protein ?? 0) * multiplier;
      calculatedCalories = (food.calories ?? 0) * multiplier;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add ${food.name}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Quantity').copyWith(hintText: 'e.g. 1'),
                      onChanged: (val) {
                        setModalState(() {
                          updateCalculation(val);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(12)),
                    child: DropdownButton<String>(
                      value: selectedUnit,
                      dropdownColor: AppTheme.surface,
                      underline: const SizedBox(),
                      items: ['g', 'kg', 'count'].map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(color: Colors.white, fontSize: 13)))).toList(),
                      onChanged: (val) {
                        setModalState(() {
                          selectedUnit = val!;
                          updateCalculation(controller.text);
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPreviewStat('Protein', '${calculatedProtein.toStringAsFixed(1)}g', AppTheme.secondary),
                    _buildPreviewStat('Calories', '${calculatedCalories.toStringAsFixed(0)}', AppTheme.accent),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    final qty = double.tryParse(controller.text);
                    if (qty != null && qty > 0) {
                      ref.read(foodProvider.notifier).logFoodWithAmount(food, qty, selectedUnit);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added ${food.name} to daily log'),
                          backgroundColor: AppTheme.primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Add to Log', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showAddFoodToLibraryDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final proteinController = TextEditingController();
    final calorieController = TextEditingController();
    final fatController = TextEditingController();
    final quantityController = TextEditingController();
    String selectedUnit = 'g';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Add to Food Library', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Nutritional values based on quantity', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  const SizedBox(height: 16),
                  _buildFormField(controller: nameController, label: 'Food Name', hint: 'e.g. Chicken', validator: (v) => v!.isEmpty ? 'Required' : null),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildFormField(controller: proteinController, label: 'Protein', hint: '0g', keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildFormField(controller: calorieController, label: 'Calories', hint: '0', keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildFormField(controller: fatController, label: 'Fat (Opt)', hint: '0g', keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildFormField(controller: quantityController, label: 'Qty', hint: '100', keyboardType: TextInputType.number, validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              final val = double.tryParse(v);
                              if (val == null || val <= 0) return 'Invalid';
                              return null;
                            })),
                            const SizedBox(width: 4),
                            Container(
                              height: 54,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedUnit,
                                  dropdownColor: AppTheme.surface,
                                  items: ['g', 'kg', 'count'].map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(color: Colors.white, fontSize: 12)))).toList(),
                                  onChanged: (val) => setDialogState(() => selectedUnit = val!),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final p = double.tryParse(proteinController.text);
                  final c = double.tryParse(calorieController.text);
                  final f = double.tryParse(fatController.text);

                  if (p == null && c == null && f == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter at least one nutritional value (Protein, Calories, or Fat)'),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }

                  ref.read(foodProvider.notifier).addFood(
                    name: nameController.text,
                    protein: p,
                    calories: c,
                    fat: f,
                    servingSize: double.parse(quantityController.text),
                    unit: selectedUnit,
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Save to Library'),
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalSettingsDialog(BuildContext context, WidgetRef ref) {
    final proteinController = TextEditingController();
    final calorieController = TextEditingController();
    final fatController = TextEditingController();
    final state = ref.read(foodProvider).value;
    final currentGoal = state?.dailyGoal;
    int selectedDuration = 28;

    if (currentGoal != null) {
      proteinController.text = currentGoal.proteinGoal.toString();
      calorieController.text = currentGoal.calorieGoal.toString();
      fatController.text = currentGoal.fatGoal?.toString() ?? '';
      selectedDuration = currentGoal.durationInDays;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Goal Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFormField(controller: proteinController, label: 'Daily Protein (g)', hint: 'e.g. 150', keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                _buildFormField(controller: calorieController, label: 'Daily Calories (kcal)', hint: 'e.g. 2500', keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                _buildFormField(controller: fatController, label: 'Daily Fat (Optional)', hint: 'e.g. 70', keyboardType: TextInputType.number),
                const SizedBox(height: 20),
                const Align(alignment: Alignment.centerLeft, child: Text('Goal Duration', style: TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.bold))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDurationChip(setDialogState, '4 Weeks', 28, selectedDuration, (val) => selectedDuration = val),
                    const SizedBox(width: 8),
                    _buildDurationChip(setDialogState, '8 Weeks', 56, selectedDuration, (val) => selectedDuration = val),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
            ElevatedButton(
              onPressed: () {
                final p = double.tryParse(proteinController.text);
                final c = double.tryParse(calorieController.text);
                if (p != null && c != null) {
                  ref.read(foodProvider.notifier).setGoal(protein: p, calories: c, fat: double.tryParse(fatController.text), duration: selectedDuration);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationChip(StateSetter setDialogState, String label, int days, int current, Function(int) onSelect) {
    final isSelected = current == days;
    return GestureDetector(
      onTap: () => setDialogState(() => onSelect(days)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.surface, width: 1),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildFormField({required TextEditingController controller, required String label, required String hint, TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: _inputDecoration(label).copyWith(hintText: hint),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
      filled: true,
      fillColor: AppTheme.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 1)),
      errorStyle: const TextStyle(fontSize: 10),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
