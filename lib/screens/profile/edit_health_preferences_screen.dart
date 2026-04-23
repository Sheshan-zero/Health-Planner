import 'package:flutter/material.dart';

import 'package:health_planner/models/health_goals.dart';
import 'package:health_planner/services/firestore_user_service.dart';

class EditHealthPreferencesScreen
    extends StatefulWidget {
  final String uid;
  final HealthGoals initialGoals;

  const EditHealthPreferencesScreen({
    Key? key,
    required this.uid,
    required this.initialGoals,
  }) : super(key: key);

  @override
  State<EditHealthPreferencesScreen> createState() =>
      _EditHealthPreferencesScreenState();
}

class _EditHealthPreferencesScreenState
    extends State<EditHealthPreferencesScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _waterController;
  late TextEditingController _stepsController;
  late TextEditingController _workoutsController;

  final _userService = FirestoreUserService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final g = widget.initialGoals;
    _caloriesController = TextEditingController(
      text: (g.dailyCaloriesTarget ?? 0).toString(),
    );
    _proteinController = TextEditingController(
      text: (g.dailyProteinTarget ?? 0).toString(),
    );
    _carbsController = TextEditingController(
      text: (g.dailyCarbTarget ?? 0).toString(),
    );
    _fatController = TextEditingController(
      text: (g.dailyFatTarget ?? 0).toString(),
    );
    _waterController = TextEditingController(
      text: (g.dailyWaterTargetLiters ?? 0.0)
          .toStringAsFixed(1),
    );
    _stepsController = TextEditingController(
      text: (g.dailyStepGoal ?? 0).toString(),
    );
    _workoutsController = TextEditingController(
      text:
          (g.weeklyWorkoutSessions ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _waterController.dispose();
    _stepsController.dispose();
    _workoutsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final updated = widget.initialGoals.copyWith(
        // ints
        dailyCaloriesTarget:
            int.parse(_caloriesController.text.trim()),
        dailyProteinTarget:
            int.parse(_proteinController.text.trim()),
        dailyCarbTarget:
            int.parse(_carbsController.text.trim()),
        dailyFatTarget:
            int.parse(_fatController.text.trim()),
        // double
        dailyWaterTargetLiters:
            double.parse(_waterController.text.trim()),
        // ints
        dailyStepGoal:
            int.parse(_stepsController.text.trim()),
        weeklyWorkoutSessions: int.parse(
          _workoutsController.text.trim(),
        ),
      );

      await _userService.saveHealthGoals(
          widget.uid, updated);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      // ignore: avoid_print
      print('Error saving health goals: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to save health preferences.',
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

  String? _requiredNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    if (double.tryParse(value.trim()) == null) {
      return 'Enter a valid number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Edit Health Preferences'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _caloriesController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration:
                    const InputDecoration(
                  labelText: 'Daily calories (kcal)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _proteinController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration: const InputDecoration(
                  labelText: 'Daily protein (g)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _carbsController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration: const InputDecoration(
                  labelText: 'Daily carbs (g)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fatController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration: const InputDecoration(
                  labelText: 'Daily fats (g)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _waterController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: true),
                decoration:
                    const InputDecoration(
                  labelText: 'Daily water (L)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stepsController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration:
                    const InputDecoration(
                  labelText: 'Daily steps',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _workoutsController,
                keyboardType:
                    TextInputType.numberWithOptions(
                        decimal: false),
                decoration:
                    const InputDecoration(
                  labelText:
                      'Weekly workouts (sessions)',
                ),
                validator: _requiredNumber,
              ),
              const SizedBox(height: 24),
              SizedBox(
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
            ],
          ),
        ),
      ),
    );
  }
}
