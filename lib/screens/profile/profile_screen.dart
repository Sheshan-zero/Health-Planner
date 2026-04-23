import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/user_profile.dart';
import 'package:health_planner/models/health_goals.dart';
import 'package:health_planner/models/notification_settings.dart';
import 'package:health_planner/models/connected_device.dart';
import 'package:health_planner/services/firestore_user_service.dart';
import 'package:health_planner/screens/profile/edit_profile_screen.dart';
import 'package:health_planner/screens/profile/edit_health_preferences_screen.dart';
import 'package:health_planner/screens/profile/notification_settings_screen.dart';
import 'package:health_planner/screens/profile/device_integration_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  Future<Map<String, dynamic>> _loadProfileData(
      String uid) async {
    final userService = FirestoreUserService();
    final profileFuture = userService.getUserProfile(uid);
    final goalsFuture = userService.getHealthGoals(uid);
    final notifFuture =
        userService.fetchNotificationSettings(uid);
    final devicesFuture = userService.fetchDevices(uid);

    final results = await Future.wait([
      profileFuture,
      goalsFuture,
      notifFuture,
      devicesFuture,
    ]);

    return {
      'profile': results[0] as UserProfile?,
      'goals': results[1] as HealthGoals?,
      'notifications': results[2] as NotificationSettings,
      'devices':
          results[3] as List<ConnectedDevice>,
    };
  }

  int _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return 0;
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month &&
            now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view your profile.'),
        ),
      );
    }

    final uid = user.uid;
    final email = user.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _loadProfileData(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading profile:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final data =
              snapshot.data ?? <String, dynamic>{};
          final profile =
              data['profile'] as UserProfile?;
          final goals =
              data['goals'] as HealthGoals?;
          final notifications =
              data['notifications']
                  as NotificationSettings;
          final devices =
              (data['devices'] as List<ConnectedDevice>);

          final displayName =
              profile?.fullName ?? 'Your Name';
          final age = _calculateAge(profile?.birthDate);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius:
                        BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.1),
                        child: Icon(
                          Icons.person,
                          size: 32,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall,
                            ),
                            if (age > 0)
                              Text(
                                '$age years',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Personal info
                Text(
                  'Personal Info',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius:
                        BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        label: 'Gender',
                        value: profile?.gender ?? '-',
                      ),
                      _InfoRow(
                        label: 'Height',
                        value: profile?.heightCm != null
                            ? '${profile!.heightCm!.toStringAsFixed(1)} cm'
                            : '-',
                      ),
                      _InfoRow(
                        label: 'Weight',
                        value: profile?.weightKg != null
                            ? '${profile!.weightKg!.toStringAsFixed(1)} kg'
                            : '-',
                      ),
                      _InfoRow(
                        label: 'Birth date',
                        value: profile?.birthDate != null
                            ? DateFormat.yMMMd().format(
                                profile!.birthDate!)
                            : '-',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Health goals
                Text(
                  'Health Goals',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius:
                        BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: goals == null
                      ? const Text(
                          'No goals set yet.',
                        )
                      : Column(
                          children: [
                            _InfoRow(
                              label: 'Calories',
                              value:
                                  '${goals.dailyCaloriesTarget ?? 0} kcal',
                            ),
                            _InfoRow(
                              label: 'Protein',
                              value:
                                  '${goals.dailyProteinTarget ?? 0} g',
                            ),
                            _InfoRow(
                              label: 'Carbs',
                              value:
                                  '${goals.dailyCarbTarget ?? 0} g',
                            ),
                            _InfoRow(
                              label: 'Fats',
                              value:
                                  '${goals.dailyFatTarget ?? 0} g',
                            ),
                            _InfoRow(
                              label: 'Water',
                              value:
                                  '${(goals.dailyWaterTargetLiters ?? 0.0).toStringAsFixed(1)} L',
                            ),
                            _InfoRow(
                              label: 'Steps',
                              value:
                                  '${goals.dailyStepGoal ?? 0} steps',
                            ),
                            _InfoRow(
                              label: 'Workouts / week',
                              value:
                                  '${goals.weeklyWorkoutSessions ?? 0}',
                            ),
                          ],
                        ),
                ),

                const SizedBox(height: 16),

                // Settings section
                Text(
                  'Settings',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.edit,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                        title:
                            const Text('Edit Profile'),
                        onTap: () async {
                          if (profile == null) return;
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(
                                initialProfile:
                                    profile,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.favorite_outline,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                        title: const Text(
                            'Edit Health Preferences'),
                        onTap: () async {
                          if (goals == null) return;
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditHealthPreferencesScreen(
                                uid: uid,
                                initialGoals:
                                    goals,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.notifications_active,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                        title: const Text(
                            'Notification Settings'),
                        subtitle: Text(
                          'Water: ${notifications.water ? 'On' : 'Off'}, Workout: ${notifications.workout ? 'On' : 'Off'}',
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  NotificationSettingsScreen(
                                uid: uid,
                                initial:
                                    notifications,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.watch,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                        title: const Text(
                            'Connected Devices'),
                        subtitle: Text(
                          '${devices.length} device(s) connected',
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DeviceIntegrationScreen(
                                uid: uid,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.logout,
                          color: Colors.redAccent,
                        ),
                        title: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                        onTap: () async {
                          await FirebaseAuth.instance
                              .signOut();
                          // Auth state listener in main.dart
                          // will navigate back to auth flow.
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    Key? key,
    required this.label,
    required this.value,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
