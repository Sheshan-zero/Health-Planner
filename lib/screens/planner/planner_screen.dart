import 'package:flutter/material.dart';
import 'package:health_planner/screens/planner/meals_planner_screen.dart';
import 'package:health_planner/screens/planner/water_planner_screen.dart';
import 'package:health_planner/screens/planner/workout_planner_screen.dart';
import 'package:health_planner/screens/planner/medication_planner_screen.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Planner'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Meals'),
              Tab(text: 'Water'),
              Tab(text: 'Workouts'),
              Tab(text: 'Medication'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            MealsPlannerScreen(),
            WaterPlannerScreen(),
            WorkoutPlannerScreen(),
            MedicationPlannerScreen(),
          ],
        ),
      ),
    );
  }
}
