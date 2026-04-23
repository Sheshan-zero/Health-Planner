import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:health_planner/models/achievement.dart';
import 'package:health_planner/services/firestore_progress_service.dart';
import 'package:health_planner/widgets/achievement_badge.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Please log in to view achievements.'),
      );
    }

    final uid = user.uid;
    final progressService = FirestoreProgressService();

    return FutureBuilder<List<Achievement>>(
      future: progressService.getAchievements(uid),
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
              'Error loading achievements:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final achievements = snapshot.data ?? [];

        if (achievements.isEmpty) {
          return const Center(
            child: Text(
              'Start logging your day to unlock achievements!',
              textAlign: TextAlign.center,
            ),
          );
        }

        final earned = achievements
            .where((a) => a.earned)
            .toList();
        final locked = achievements
            .where((a) => !a.earned)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (earned.isNotEmpty) ...[
                Text(
                  'Unlocked',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),
                const SizedBox(height: 8),
                ...earned.map(
                  (a) => AchievementBadge(achievement: a),
                ),
                const SizedBox(height: 24),
              ],
              Text(
                'Locked',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              ...locked.map(
                (a) => AchievementBadge(achievement: a),
              ),
              if (locked.isEmpty && earned.isNotEmpty)
                const Text(
                  'You have unlocked all achievements so far. 🎉',
                ),
            ],
          ),
        );
      },
    );
  }
}
