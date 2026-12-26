import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordblitz/services/notification_service.dart';
import 'package:wordblitz/services/alarm_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  int _intervalMinutes = 15;
  TimeOfDay _startTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 23, minute: 45);
  bool _isSamsung = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final isSamsung = await AlarmService.isSamsungDevice;
    setState(() {
      _notificationsEnabled = prefs.getBool('notif_enabled') ?? true;
      _intervalMinutes = prefs.getInt('notif_interval') ?? 15;
      _startTime = TimeOfDay(
        hour: prefs.getInt('notif_start_h') ?? 7,
        minute: prefs.getInt('notif_start_m') ?? 0,
      );
      _endTime = TimeOfDay(
        hour: prefs.getInt('notif_end_h') ?? 23,
        minute: prefs.getInt('notif_end_m') ?? 45,
      );
      _isSamsung = isSamsung;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled', _notificationsEnabled);
    await prefs.setInt('notif_interval', _intervalMinutes);
    await prefs.setInt('notif_start_h', _startTime.hour);
    await prefs.setInt('notif_start_m', _startTime.minute);
    await prefs.setInt('notif_end_h', _endTime.hour);
    await prefs.setInt('notif_end_m', _endTime.minute);

    if (_notificationsEnabled) {
      await NotificationService.schedulePeriodicTask(
          intervalMinutes: _intervalMinutes);
    } else {
      await NotificationService.cancelAll();
    }

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Settings saved ✓')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        children: [
          // ── Notifications ──────────────────────────────────────────────
          _SectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Enable notifications'),
            subtitle: const Text('Receive vocabulary words throughout the day'),
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          ListTile(
            title: const Text('Interval'),
            subtitle: Text('Every $_intervalMinutes minutes'),
            enabled: _notificationsEnabled,
            trailing: DropdownButton<int>(
              value: _intervalMinutes,
              onChanged: _notificationsEnabled
                  ? (v) => setState(() => _intervalMinutes = v!)
                  : null,
              items: const [
                DropdownMenuItem(value: 15, child: Text('15 min')),
                DropdownMenuItem(value: 30, child: Text('30 min')),
                DropdownMenuItem(value: 60, child: Text('1 hour')),
                DropdownMenuItem(value: 120, child: Text('2 hours')),
              ],
            ),
          ),
          ListTile(
            title: const Text('Active from'),
            subtitle: Text(_startTime.format(context)),
            enabled: _notificationsEnabled,
            trailing: const Icon(Icons.access_time),
            onTap: _notificationsEnabled
                ? () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _startTime);
                    if (t != null) setState(() => _startTime = t);
                  }
                : null,
          ),
          ListTile(
            title: const Text('Active until'),
            subtitle: Text(_endTime.format(context)),
            enabled: _notificationsEnabled,
            trailing: const Icon(Icons.access_time),
            onTap: _notificationsEnabled
                ? () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _endTime);
                    if (t != null) setState(() => _endTime = t);
                  }
                : null,
          ),

          const Divider(),

          // ── Samsung optimization indicator ────────────────────────────
          if (_isSamsung)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Samsung optimization active'),
                  subtitle: Text(
                    'Using exact alarms instead of WorkManager to ensure '
                    'notifications fire reliably on Samsung devices.',
                  ),
                ),
              ),
            ),

          // ── About ──────────────────────────────────────────────────────
          _SectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.flash_on),
            title: const Text('WordBlitz'),
            subtitle: const Text('Version 1.0.0\nLearn vocabulary passively'),
            isThreeLine: true,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
