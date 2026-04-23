import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/models/workout_entry.dart';
import 'package:health_planner/services/firestore_planner_service.dart';

class WorkoutPlannerScreen extends StatefulWidget {
  const WorkoutPlannerScreen({super.key});

  @override
  State<WorkoutPlannerScreen> createState() =>
      _WorkoutPlannerScreenState();
}

class _WorkoutPlannerScreenState extends State<WorkoutPlannerScreen> {
  late DateTime _selectedDate;
  late String _dateId;
  late FirestorePlannerService _plannerService;
  Future<List<WorkoutEntry>>? _workoutsFuture;

  @override
  void initState() {
    super.initState();
    _plannerService = FirestorePlannerService();
    _selectedDate = DateTime.now();
    _dateId = _plannerService.dateIdFromDate(_selectedDate);
    _refreshWorkouts();
  }

  void _refreshWorkouts() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _workoutsFuture =
          _plannerService.getWorkouts(user.uid, _dateId);
    });
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat('EEE, d MMM');
    return formatter.format(date);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateId = _plannerService.dateIdFromDate(picked);
      });
      _refreshWorkouts();
    }
  }

  Future<void> _openAddWorkoutSheet() async {
    final result = await showModalBottomSheet<WorkoutEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AddWorkoutSheet(),
    );

    if (result != null) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      try {
        await _plannerService.addWorkout(
          user.uid,
          _dateId,
          result,
        );
        _refreshWorkouts();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add workout: $e')),
        );
      }
    }
  }

  Future<void> _deleteWorkout(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _plannerService.deleteWorkout(user.uid, _dateId, id);
      _refreshWorkouts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete workout: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Date selector
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                _formatDate(_selectedDate),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: const Text('Change'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<WorkoutEntry>>(
            future: _workoutsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                      'Error loading workouts: ${snapshot.error}'),
                );
              }
              final workouts = snapshot.data ?? [];

              if (workouts.isEmpty) {
                return const Center(
                  child: Text(
                    'No workouts logged for this day.\nTap "+" to add one.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final totalDuration = workouts.fold<int>(
                  0, (sum, w) => sum + w.durationMin);
              final totalCalories = workouts.fold<int>(
                  0, (sum, w) => sum + (w.caloriesBurned ?? 0));

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Total: $totalDuration min • $totalCalories kcal burned',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: workouts.length,
                      itemBuilder: (context, index) {
                        final workout = workouts[index];
                        return Dismissible(
                          key: ValueKey(workout.id ?? index),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16),
                            child: const Icon(Icons.delete,
                                color: Colors.white),
                          ),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            return await showDialog<bool>(
                                  context: context,
                                  builder: (context) =>
                                      AlertDialog(
                                    title: const Text(
                                        'Delete workout'),
                                    content: const Text(
                                        'Are you sure you want to delete this workout?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context)
                                                .pop(false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context)
                                                .pop(true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;
                          },
                          onDismissed: (_) {
                            if (workout.id != null) {
                              _deleteWorkout(workout.id!);
                            }
                          },
                          child: ListTile(
                            leading: const Icon(Icons.fitness_center),
                            title: Text(workout.type),
                            subtitle: Text(
                              '${workout.durationMin} min'
                              '${workout.caloriesBurned != null ? ' • ${workout.caloriesBurned} kcal' : ''}',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FloatingActionButton.extended(
            onPressed: _openAddWorkoutSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add Workout'),
          ),
        ),
      ],
    );
  }
}

class _AddWorkoutSheet extends StatefulWidget {
  const _AddWorkoutSheet();

  @override
  State<_AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<_AddWorkoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  @override
  void dispose() {
    _typeController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  String? _validateNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    if (int.tryParse(value.trim()) == null) {
      return 'Please enter a valid number for $label.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final caloriesText = _caloriesController.text.trim();
    final calories = int.tryParse(caloriesText);

    final workout = WorkoutEntry(
      type: _typeController.text.trim(),
      durationMin: int.parse(_durationController.text.trim()),
      caloriesBurned: calories,
    );

    Navigator.of(context).pop(workout);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomInset,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Workout',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _typeController,
                    decoration: const InputDecoration(
                      labelText: 'Workout type (e.g. Running)',
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'workout type'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'Duration (minutes)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, 'duration'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _caloriesController,
                    decoration: const InputDecoration(
                      labelText: 'Calories burned (optional)',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save workout'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
