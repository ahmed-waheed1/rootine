import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Persisted to Hive box 'settings' under key 'theme_mode' as index (0=system, 1=light, 2=dark).
final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
