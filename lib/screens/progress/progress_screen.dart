import 'package:flutter/material.dart';

import 'package:health_planner/screens/progress/weekly_progress_screen.dart';
import 'package:health_planner/screens/progress/monthly_progress_screen.dart';
import 'package:health_planner/screens/progress/achievements_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Progress'),
          centerTitle: false,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Week'),
              Tab(text: 'Month'),
              Tab(text: 'Achievements'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            WeeklyProgressScreen(),
            MonthlyProgressScreen(),
            AchievementsScreen(),
          ],
        ),
      ),
    );
  }
}
