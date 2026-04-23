import 'package:flutter/material.dart';

import 'package:health_planner/models/notification_settings.dart';
import 'package:health_planner/services/firestore_user_service.dart';

class NotificationSettingsScreen
    extends StatefulWidget {
  final String uid;
  final NotificationSettings initial;

  const NotificationSettingsScreen({
    Key? key,
    required this.uid,
    required this.initial,
  }) : super(key: key);

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late NotificationSettings _settings;
  final _userService = FirestoreUserService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _settings = widget.initial;
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
    });

    try {
      await _userService.saveNotificationSettings(
        widget.uid,
        _settings,
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      // ignore: avoid_print
      print('Error saving notification settings: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to save notification settings.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Notification Settings'),
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Water reminders'),
            subtitle: const Text(
              'Remind me to drink water regularly.',
            ),
            value: _settings.water,
            onChanged: (value) {
              setState(() {
                _settings =
                    _settings.copyWith(water: value);
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Medication reminders'),
            subtitle: const Text(
              'Notify me when it is time to take medication.',
            ),
            value: _settings.medication,
            onChanged: (value) {
              setState(() {
                _settings =
                    _settings.copyWith(
                        medication: value);
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Workout reminders'),
            subtitle: const Text(
              'Encourage me to complete planned workouts.',
            ),
            value: _settings.workout,
            onChanged: (value) {
              setState(() {
                _settings =
                    _settings.copyWith(
                        workout: value);
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('General notifications'),
            subtitle: const Text(
              'General tips and updates.',
            ),
            value: _settings.general,
            onChanged: (value) {
              setState(() {
                _settings =
                    _settings.copyWith(
                        general: value);
              });
            },
          ),
          const Spacer(),
          Padding(
            padding:
                const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
