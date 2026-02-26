import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'habit_screen.dart';
import 'analytics_screen.dart';
import 'food_screen.dart';
import '../providers/app_mode_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appModeProvider);

    // Reset to first tab when mode changes
    ref.listen(appModeProvider, (previous, next) {
      if (previous != next) {
        setState(() {
          _selectedIndex = 0;
        });
      }
    });

    // Filter screens based on mode
    final List<Widget> screens = mode == AppMode.habits
        ? [const HabitScreen(), const AnalyticsScreen()]
        : [const FoodScreen(), const AnalyticsScreen()];

    // Reset index if it becomes invalid (e.g. food mode only has 2 screens but index was 2)
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    final List<NavigationDestination> destinations = mode == AppMode.habits
        ? [
            const NavigationDestination(
              icon: FaIcon(FontAwesomeIcons.checkDouble, size: 20),
              label: 'Habits',
            ),
            const NavigationDestination(
              icon: FaIcon(FontAwesomeIcons.chartLine, size: 20),
              label: 'Analytics',
            ),
          ]
        : [
            const NavigationDestination(
              icon: FaIcon(FontAwesomeIcons.utensils, size: 20),
              label: 'Food',
            ),
            const NavigationDestination(
              icon: FaIcon(FontAwesomeIcons.chartLine, size: 20),
              label: 'Analytics',
            ),
          ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: destinations,
      ),
    );
  }
}
