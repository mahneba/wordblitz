import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/services/notification_service.dart';
import 'package:wordblitz/services/alarm_service.dart';
import 'package:wordblitz/services/widget_service.dart';
import 'package:wordblitz/ui/home/home_screen.dart';
import 'package:wordblitz/ui/import/import_screen.dart';
import 'package:wordblitz/ui/sets/sets_screen.dart';
import 'package:wordblitz/ui/settings/settings_screen.dart';
import 'package:workmanager/workmanager.dart';

// Background task dispatcher — must be top-level
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == 'send_word_notification') {
      WidgetsFlutterBinding.ensureInitialized();
      // Use initBackground: no Activity is present, so permission cannot be
      // requested and the call would fail silently or throw.
      await NotificationService.initBackground();

      final prefs = await SharedPreferences.getInstance();

      // Respect quiet hours configured in Settings
      final enabled = prefs.getBool('notif_enabled') ?? true;
      if (!enabled) return Future.value(true);

      final now = DateTime.now();
      final startH = prefs.getInt('notif_start_h') ?? 7;
      final startM = prefs.getInt('notif_start_m') ?? 0;
      final endH = prefs.getInt('notif_end_h') ?? 23;
      final endM = prefs.getInt('notif_end_m') ?? 45;
      final startMinutes = startH * 60 + startM;
      // Midnight (0:0) as end time means end of day (1440 min)
      final endMinutes = (endH == 0 && endM == 0) ? 24 * 60 : endH * 60 + endM;
      final nowMinutes = now.hour * 60 + now.minute;

      if (nowMinutes < startMinutes || nowMinutes >= endMinutes) {
        return Future.value(true); // outside quiet hours, skip silently
      }

      final db = AppDatabase();
      final word = await db.getRandomWord();
      if (word != null) {
        await NotificationService.showWordNotification(word);
        await WidgetService.updateWidget(word);
      }
      await db.close();
    }
    return Future.value(true);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();
  await WidgetService.init();
  await AlarmService.init();
  await Workmanager().initialize(callbackDispatcher);

  // Re-register the periodic task on every launch so it survives app restarts.
  // keepExisting:true preserves an already-running task and its timer.
  final prefs = await SharedPreferences.getInstance();
  final notifEnabled = prefs.getBool('notif_enabled') ?? true;
  if (notifEnabled) {
    final intervalMinutes = prefs.getInt('notif_interval') ?? 15;
    await NotificationService.schedulePeriodicTask(
      intervalMinutes: intervalMinutes,
      keepExisting: true,
    );
  }

  // Reschedule exact alarms after reboot (Samsung path)
  await AlarmService.rescheduleAfterReboot();

  runApp(
    Provider<AppDatabase>(
      create: (_) => AppDatabase(),
      dispose: (_, db) => db.close(),
      child: const WordBlitzApp(),
    ),
  );
}

class WordBlitzApp extends StatelessWidget {
  const WordBlitzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordBlitz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;
  StreamSubscription<(int, int?)>? _notifSub;

  @override
  void initState() {
    super.initState();
    // Switch to Study tab whenever a notification is tapped.
    // This covers the case where the user is on a different tab when the
    // tap arrives, so HomeScreen is not in the tree and cannot react itself.
    _notifSub = NotificationService.wordTapStream.listen((_) {
      if (_selectedIndex != 0) setState(() => _selectedIndex = 0);
    });
    _screens = [
      HomeScreen(onGoToImport: () => setState(() => _selectedIndex = 2)),
      const SetsScreen(),
      const ImportScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.flash_on), label: 'Study'),
          NavigationDestination(icon: Icon(Icons.library_books), label: 'Sets'),
          NavigationDestination(icon: Icon(Icons.upload_file), label: 'Import'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
