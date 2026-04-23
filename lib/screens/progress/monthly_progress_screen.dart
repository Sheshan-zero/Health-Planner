import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:health_planner/models/monthly_stats.dart';
import 'package:health_planner/services/firestore_progress_service.dart';
import 'package:health_planner/widgets/chart_bar.dart';

class MonthlyProgressScreen extends StatefulWidget {
  const MonthlyProgressScreen({Key? key}) : super(key: key);

  @override
  State<MonthlyProgressScreen> createState() =>
      _MonthlyProgressScreenState();
}

class _MonthlyProgressScreenState
    extends State<MonthlyProgressScreen> {
  final _progressService = FirestoreProgressService();
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      1,
    );
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + 1,
        1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Please log in to view progress.'),
      );
    }
    final uid = user.uid;
    final monthLabel = DateFormat.yMMMM().format(_selectedMonth);

    return StreamBuilder<MonthlyStats>(
      stream: _progressService.watchMonthlyStats(
        uid,
        _selectedMonth,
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
              'Error loading monthly stats:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final stats = snapshot.data ??
            MonthlyStats.empty(
              _selectedMonth,
              _progressService
                  .getDaysInMonth(_selectedMonth),
            );

        final labels = List<String>.generate(
          stats.daysInMonth,
          (index) => '${index + 1}',
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month selector
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _previousMonth,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    monthLabel,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  IconButton(
                    onPressed: _nextMonth,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary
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
                'Monthly Calories',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyCalories
                    .map((e) => e.toDouble())
                    .toList(),
                labels: labels,
              ),

              const SizedBox(height: 24),
              Text(
                'Monthly Water (ml)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyWaterMl
                    .map((e) => e.toDouble())
                    .toList(),
                labels: labels,
              ),

              const SizedBox(height: 24),
              Text(
                'Monthly Steps',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailySteps
                    .map((e) => e.toDouble())
                    .toList(),
                labels: labels,
              ),

              const SizedBox(height: 24),
              Text(
                'Monthly Workouts',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 8),
              StatsBarChart(
                values: stats.dailyWorkouts
                    .map((e) => e.toDouble())
                    .toList(),
                labels: labels,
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
