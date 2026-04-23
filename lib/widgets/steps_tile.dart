// lib/widgets/steps_tile.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StepsTile extends StatelessWidget {
  const StepsTile({
    super.key,
    required this.uid,
  });

  final String uid;

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final DateTime now = DateTime.now();
    final DateTime dateOnly = DateTime(now.year, now.month, now.day);
    final String dateId =
        '${dateOnly.year.toString().padLeft(4, '0')}-'
        '${dateOnly.month.toString().padLeft(2, '0')}-'
        '${dateOnly.day.toString().padLeft(2, '0')}';

    final DocumentReference<Map<String, dynamic>> docRef = db
        .collection('users')
        .doc(uid)
        .collection('daily_overview')
        .doc(dateId);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: docRef.snapshots(),
      builder: (BuildContext context,
          AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildCard(
            context,
            steps: null,
            goal: null,
            loading: true,
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _buildCard(context, steps: 0, goal: null);
        }

        final Map<String, dynamic>? data = snapshot.data!.data();
        final int steps = (data?['totalSteps'] as num?)?.toInt() ?? 0;
        final int? goal = (data?['stepGoal'] as num?)?.toInt();

        return _buildCard(context, steps: steps, goal: goal);
      },
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required int? steps,
    required int? goal,
    bool loading = false,
  }) {
    final ThemeData theme = Theme.of(context);
    final int stepsValue = steps ?? 0;
    final int goalValue = goal ?? 10000; // default goal if not in Firestore
    final double progress =
        goalValue > 0 ? (stepsValue / goalValue).clamp(0.0, 1.0) : 0.0;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.directions_walk,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Steps today',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$stepsValue',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Goal: $goalValue steps',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}
