import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/weekly_stats.dart';
import 'package:health_planner/services/firestore_progress_service.dart';
import 'package:health_planner/widgets/chart_bar.dart';

class WeeklyProgressScreen extends StatefulWidget {
  const WeeklyProgressScreen({Key? key}) : super(key: key);

  @override
  State<WeeklyProgressScreen> createState() =>
      _WeeklyProgressScreenState();
}

class _WeeklyProgressScreenState
    extends State<WeeklyProgressScreen> {
  final _progressService = FirestoreProgressService();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  void _goToPreviousWeek() {
    setState(() {
      _selectedDate =
          _selectedDate.subtract(const Duration(days: 7));
    });
  }

  void _goToNextWeek() {
    setState(() {
      _selectedDate =
          _selectedDate.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser; // user is logged in here
    if (user == null) {
      return const Center(
        child: Text('Please log in to view progress.'),
      );
    }

    final uid = user.uid;
    final weekStart =
        _progressService.getWeekStart(_selectedDate);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekLabel =
        '${DateFormat.MMMd().format(weekStart)} - ${DateFormat.MMMd().format(weekEnd)}';

    return StreamBuilder<WeeklyStats>(
      stream: _progressService.watchWeeklyStats(
        uid,
        _selectedDate,
      ),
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
              'Error loading weekly stats:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final stats = snapshot.data ??
            WeeklyStats.empty(
              weekStart,
              _progressService.getWeekDates(_selectedDate),
            );

        final dayLabels = stats.dates
            .map((d) => DateFormat.E().format(d).substring(0, 2))
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Week selector
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _goToPreviousWeek,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Column(
                    children: [
                      const Text(
                        'Week of',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        weekLabel,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium,
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: _goToNextWeek,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary cards
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Avg Calories',
                      value:
                          stats.averageCalories.toStringAsFixed(0),
                      unit: 'kcal',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Avg Water',
                      value: (stats.averageWaterMl / 1000.0)
                          .toStringAsFixed(1),
                      unit: 'L',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Avg Steps',
                      value: stats.averageSteps
                          .toStringAsFixed(0),
                      unit: 'steps',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Avg Workouts',
                      value: stats.averageWorkouts
                          .toStringAsFixed(1),
                      unit: '/day',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'Weekly Calories',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyCalories
                    .map((e) => e.toDouble())
                    .toList(),
                labels: dayLabels,
              ),

              const SizedBox(height: 24),
              Text(
                'Weekly Water (ml)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyWaterMl
                    .map((e) => e.toDouble())
                    .toList(),
                labels: dayLabels,
              ),

              const SizedBox(height: 24),
              Text(
                'Weekly Steps',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailySteps
                    .map((e) => e.toDouble())
                    .toList(),
                labels: dayLabels,
              ),

              const SizedBox(height: 24),
              Text(
                'Weekly Workouts',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyWorkouts
                    .map((e) => e.toDouble())
                    .toList(),
                labels: dayLabels,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;

  const _SummaryCard({
    Key? key,
    required this.title,
    required this.value,
    required this.unit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
