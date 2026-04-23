import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/core/constants/app_colors.dart';
import 'package:health_planner/models/daily_overview.dart';
import 'package:health_planner/models/health_goals.dart';
import 'package:health_planner/models/user_profile.dart';
import 'package:health_planner/services/auth_service.dart';
import 'package:health_planner/services/firestore_daily_service.dart';
import 'package:health_planner/services/firestore_user_service.dart';
import 'package:health_planner/widgets/progress_ring.dart';
import 'package:health_planner/widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await AuthService().signOut();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out')),
    );
  }

  String _formatDate(DateTime date) {
    // Example: Friday, 7 December
    final formatter = DateFormat('EEEE, d MMMM');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('No user logged in.'),
        ),
      );
    }

    final uid = firebaseUser.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: StreamBuilder<UserProfile?>(
        stream: FirestoreUserService().userProfileStream(uid),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (profileSnapshot.hasError) {
            return Center(
              child: Text(
                  'Error loading profile: ${profileSnapshot.error}'),
            );
          }

          final userProfile = profileSnapshot.data;

          if (userProfile == null) {
            return const Center(child: Text('Profile not found.'));
          }

          final firstName =
              (userProfile.fullName ?? userProfile.email ?? 'friend')
                  .split(' ')
                  .first;

          return FutureBuilder<HealthGoals?>(
            future: FirestoreUserService().getHealthGoals(uid),
            builder: (context, goalsSnapshot) {
              if (goalsSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              if (goalsSnapshot.hasError) {
                return Center(
                  child: Text(
                      'Error loading health goals: ${goalsSnapshot.error}'),
                );
              }

            
              final goals = goalsSnapshot.data;

              // Fallback goals (avoid division by zero)
              final dailyCaloriesTarget =
                  goals?.dailyCaloriesTarget ?? 2000;
              final dailyProteinTarget =
                  goals?.dailyProteinTarget ?? 100;
              final dailyCarbTarget =
                  goals?.dailyCarbTarget ?? 250;
              final dailyFatTarget =
                  goals?.dailyFatTarget ?? 70;
              final dailyWaterLiters =
                  goals?.dailyWaterTargetLiters ?? 2.0;
              final dailyWaterMlTarget =
                  (dailyWaterLiters * 1000).toInt();
              final dailyStepGoal = goals?.dailyStepGoal ?? 8000;
              final weeklyWorkoutTarget =
                  goals?.weeklyWorkoutSessions ?? 3;

              return StreamBuilder<DailyOverview?>(
                stream:
                    FirestoreDailyService().watchTodayOverview(uid),
                builder: (context, dailySnapshot) {
                  if (dailySnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  if (dailySnapshot.hasError) {
                    return Center(
                      child: Text(
                          'Error loading today\'s data: ${dailySnapshot.error}'),
                    );
                  }

                  final overview =
                      dailySnapshot.data ??
                          DailyOverview(
                            uid: uid,
                            dateId:
                                FirestoreDailyService().getTodayDateId(),
                          );

                  final now = DateTime.now();

                  final caloriesProgress =
                      overview.totalCalories / dailyCaloriesTarget;
                  final waterProgress =
                      overview.totalWaterMl / dailyWaterMlTarget;
                  final stepsProgress =
                      overview.totalSteps / dailyStepGoal;
                  final workoutsProgress =
                      weeklyWorkoutTarget > 0
                          ? overview.workoutsCount /
                              weeklyWorkoutTarget
                          : 0.0;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Good morning, $firstName',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(now),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textLight,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  AppColors.primaryTeal.withOpacity(0.1),
                              child: Icon(
                                Icons.person,
                                color: AppColors.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Calories card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Calories',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  AppColors.textLight,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${overview.totalCalories} / $dailyCaloriesTarget kcal',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight:
                                                  FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Macronutrients',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  AppColors.textLight,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _MacroItem(
                                              label: 'Protein',
                                              value:
                                                  '${overview.totalProtein}g',
                                              goal:
                                                  '${dailyProteinTarget}g',
                                            ),
                                          ),
                                          Expanded(
                                            child: _MacroItem(
                                              label: 'Carbs',
                                              value:
                                                  '${overview.totalCarbs}g',
                                              goal:
                                                  '${dailyCarbTarget}g',
                                            ),
                                          ),
                                          Expanded(
                                            child: _MacroItem(
                                              label: 'Fats',
                                              value:
                                                  '${overview.totalFat}g',
                                              goal:
                                                  '${dailyFatTarget}g',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: ProgressRing(
                                    progress: caloriesProgress,
                                    size: 110,
                                    strokeWidth: 10,
                                    center: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${(caloriesProgress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight:
                                                    FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'of goal',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color:
                                                    AppColors.textLight,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Quick stats row
                        Text(
                          'Today\'s overview',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.4,
                          children: [
                            StatCard(
                              title: 'Water',
                              value:
                                  '${(overview.totalWaterMl / 1000).toStringAsFixed(1)} L',
                              subtitle:
                                  'Goal: ${dailyWaterLiters.toStringAsFixed(1)} L',
                              progress: waterProgress,
                              icon: Icons.water_drop,
                            ),
                            StatCard(
                              title: 'Steps',
                              value: '${overview.totalSteps}',
                              subtitle: 'Goal: $dailyStepGoal',
                              progress: stepsProgress,
                              icon: Icons.directions_walk,
                            ),
                            StatCard(
                              title: 'Workouts this week',
                              value:
                                  '${overview.workoutsCount} / $weeklyWorkoutTarget',
                              progress: workoutsProgress,
                              icon: Icons.fitness_center,
                            ),
                            StatCard(
                              title: 'Meals logged',
                              value: '${overview.mealsCount}',
                              subtitle: 'Today',
                              icon: Icons.restaurant,
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Achievements / streaks placeholder
                        Text(
                          'Achievements',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(
                                      Icons.emoji_events,
                                      color: AppColors.primaryTeal,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Your streaks',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '7-day hydration streak (mock data for now)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '5 days meeting step goal (mock data for now)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label;
  final String value;
  final String goal;

  const _MacroItem({
    required this.label,
    required this.value,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textLight,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Goal: $goal',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }
}
