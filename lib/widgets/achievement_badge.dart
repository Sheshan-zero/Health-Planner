import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/achievement.dart';

class AchievementBadge extends StatelessWidget {
  final Achievement achievement;

  const AchievementBadge({
    Key? key,
    required this.achievement,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isEarned = achievement.earned;
    final bgColor = isEarned
        ? theme.colorScheme.primary.withOpacity(0.1)
        : Colors.grey.shade200;
    final iconColor = isEarned
        ? theme.colorScheme.primary
        : Colors.grey;
    final textColor = isEarned
        ? theme.colorScheme.onSurface
        : Colors.grey;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEarned
              ? theme.colorScheme.primary.withOpacity(0.3)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: isEarned
                ? theme.colorScheme.primary
                : Colors.grey.shade300,
            child: Icon(
              Icons.emoji_events,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: textColor,
                  ),
                ),
                if (achievement.earnedDate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Earned on ${DateFormat.yMMMd().format(achievement.earnedDate!)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: textColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            achievement.earned
                ? Icons.check_circle
                : Icons.lock_outline,
            color: iconColor,
          ),
        ],
      ),
    );
  }
}
