import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_log.dart';
import '../providers/habit_provider.dart';
import '../../core/theme.dart';

class HabitMatrix extends ConsumerStatefulWidget {
  final List<Habit> habits;
  final List<HabitLog> logs;
  final DateTime selectedMonth;

  const HabitMatrix({
    super.key,
    required this.habits,
    required this.logs,
    required this.selectedMonth,
  });

  @override
  ConsumerState<HabitMatrix> createState() => _HabitMatrixState();
}

class _HabitMatrixState extends ConsumerState<HabitMatrix> {
  late ScrollController _headerScrollController;
  late ScrollController _bodyScrollController;

  // Dimensions as requested
  final double _firstColumnWidth = 135.0;
  final double _cellWidth = 44.0;
  final double _rowHeight = 62.0;
  final double _headerHeight = 44.0;
  final double _habitCellSize = 32.0;

  @override
  void initState() {
    super.initState();
    _headerScrollController = ScrollController();
    _bodyScrollController = ScrollController();

    // Bi-directional sync for horizontal scrolling
    _headerScrollController.addListener(() {
      if (_headerScrollController.offset != _bodyScrollController.offset) {
        _bodyScrollController.jumpTo(_headerScrollController.offset);
      }
    });

    _bodyScrollController.addListener(() {
      if (_bodyScrollController.offset != _headerScrollController.offset) {
        _headerScrollController.jumpTo(_bodyScrollController.offset);
      }
    });

    // Auto-scroll to current day if applicable
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrentDay(animated: true));
  }

  void _scrollToCurrentDay({bool animated = false}) {
    if (!mounted) return;

    final today = DateTime.now();
    double targetOffset = 0;

    if (widget.selectedMonth.year == today.year &&
        widget.selectedMonth.month == today.month) {
      // Calculate offset for current day
      targetOffset = (today.day - 1) * _cellWidth;
      
      // Ensure we don't scroll past the end
      final maxScroll = _bodyScrollController.position.maxScrollExtent;
      if (targetOffset > maxScroll) {
        targetOffset = maxScroll;
      }
    }

    if (animated) {
      _bodyScrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    } else {
      _bodyScrollController.jumpTo(targetOffset);
    }
  }

  @override
  void didUpdateWidget(HabitMatrix oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only auto-scroll if the month or year actually changed
    if (oldWidget.selectedMonth.year != widget.selectedMonth.year ||
        oldWidget.selectedMonth.month != widget.selectedMonth.month) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrentDay(animated: true));
    }
  }

  bool _isToday(int day) {
    final today = DateTime.now();
    return widget.selectedMonth.year == today.year &&
        widget.selectedMonth.month == today.month &&
        day == today.day;
  }

  @override
  void dispose() {
    _headerScrollController.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(
      widget.selectedMonth.year,
      widget.selectedMonth.month + 1,
      0,
    ).day;

    return Column(
      children: [
        // 1. Sticky Top Header Row (Dates)
        _buildTopHeader(daysInMonth),
        
        const Divider(height: 1, color: Colors.white10),
        
        // 2. Main Scrollable Area (Vertical scroll for habits, Horizontal scroll for days)
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3. Sticky Left Column (Habit Names & Stats)
                _buildFixedHabitColumn(),
                
                // 4. Scrollable Grid Body (Day Cells)
                Expanded(
                  child: SingleChildScrollView(
                    controller: _bodyScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: _buildGridCells(daysInMonth),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopHeader(int daysInMonth) {
    return Container(
      height: _headerHeight,
      color: AppTheme.background,
      child: Row(
        children: [
          // Corner cell (empty, above habit names)
          SizedBox(width: _firstColumnWidth),
          
          // Day number headers
          Expanded(
            child: SingleChildScrollView(
              controller: _headerScrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(), // Controlled by body scroll
              child: Row(
                children: List.generate(daysInMonth, (index) {
                  final dayNum = index + 1;
                  final isToday = _isToday(dayNum);

                  return Container(
                    width: _cellWidth,
                    height: _headerHeight,
                    decoration: BoxDecoration(
                      color: isToday ? AppTheme.primary.withOpacity(0.05) : null,
                      border: Border(
                        left: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
                        bottom: isToday ? const BorderSide(color: AppTheme.primary, width: 2) : BorderSide.none,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayNum.toString(),
                      style: TextStyle(
                        color: isToday ? AppTheme.primary : AppTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedHabitColumn() {
    return Column(
      children: widget.habits.map((habit) {
        final habitLogs = widget.logs.where((l) => l.habitId == habit.id).toList();
        final daysInMonth = DateTime(
          widget.selectedMonth.year,
          widget.selectedMonth.month + 1,
          0,
        ).day;
        final completionCount = habitLogs.where((l) => l.isCompleted).length;
        final completionPercent = (completionCount / daysInMonth) * 100;
        final streak = ref.read(habitProvider.notifier).calculateStreak(habit.id, habitLogs);

        return Container(
          width: _firstColumnWidth,
          height: _rowHeight,
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            "${completionPercent.toStringAsFixed(0)}%",
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 10),
                          ),
                          const SizedBox(width: 4),
                          const Text("•", style: TextStyle(color: Colors.white24, fontSize: 10)),
                          const SizedBox(width: 4),
                          const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 12),
                          Text(
                            " $streak day streak",
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Delete icon aligned to right inside the column
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                onPressed: () => _confirmDelete(context, habit),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                splashRadius: 20,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGridCells(int daysInMonth) {
    return Column(
      children: widget.habits.map((habit) {
        return Row(
          children: List.generate(daysInMonth, (dayIndex) {
            final dayNum = dayIndex + 1;
            final date = DateTime(
              widget.selectedMonth.year,
              widget.selectedMonth.month,
              dayNum,
            );
            final isCompleted = _isDateLogCompleted(habit.id, date);
            final isToday = _isToday(dayNum);

            return _HabitCell(
              width: _cellWidth,
              height: _rowHeight,
              size: _habitCellSize,
              isCompleted: isCompleted,
              isToday: isToday,
              onTap: () {
                ref.read(habitProvider.notifier).toggleHabit(habit.id, date, !isCompleted);
              },
            );
          }),
        );
      }).toList(),
    );
  }

  bool _isDateLogCompleted(String habitId, DateTime date) {
    return widget.logs.any((l) =>
        l.habitId == habitId &&
        l.date.year == date.year &&
        l.date.month == date.month &&
        l.date.day == date.day &&
        l.isCompleted);
  }

  void _confirmDelete(BuildContext context, Habit habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Delete Habit'),
        content: Text('Remove "${habit.name}" and all its history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.withOpacity(0.1),
              foregroundColor: Colors.redAccent,
              elevation: 0,
            ),
            onPressed: () {
              ref.read(habitProvider.notifier).deleteHabit(habit.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _HabitCell extends StatelessWidget {
  final double width;
  final double height;
  final double size;
  final bool isCompleted;
  final bool isToday;
  final VoidCallback onTap;

  const _HabitCell({
    required this.width,
    required this.height,
    required this.size,
    required this.isCompleted,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: isToday ? AppTheme.primary.withOpacity(0.03) : null,
          border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
            left: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
          ),
        ),
        child: Center(
          child: AnimatedScale(
            scale: isCompleted ? 1.0 : 0.9,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.primary : AppTheme.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isCompleted ? AppTheme.primary : Colors.white.withOpacity(0.1),
                  width: 1.5,
                ),
                boxShadow: isCompleted
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: isCompleted
                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
