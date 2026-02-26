import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppMode { habits, food }

final appModeProvider = StateProvider<AppMode>((ref) => AppMode.habits);
