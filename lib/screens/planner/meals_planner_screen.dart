import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_planner/core/constants/app_colors.dart';
import 'package:health_planner/models/meal_entry.dart';
import 'package:health_planner/services/firestore_planner_service.dart';

class MealsPlannerScreen extends StatefulWidget {
  const MealsPlannerScreen({super.key});

  @override
  State<MealsPlannerScreen> createState() => _MealsPlannerScreenState();
}

class _MealsPlannerScreenState extends State<MealsPlannerScreen> {
  late DateTime _selectedDate;
  late String _dateId;
  late FirestorePlannerService _plannerService;
  Future<List<MealEntry>>? _mealsFuture;

  @override
  void initState() {
    super.initState();
    _plannerService = FirestorePlannerService();
    _selectedDate = DateTime.now();
    _dateId = _plannerService.dateIdFromDate(_selectedDate);
    _refreshMeals();
  }

  void _refreshMeals() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _mealsFuture =
          _plannerService.getMeals(user.uid, _dateId);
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
      _refreshMeals();
    }
  }

  Future<void> _openAddMealSheet() async {
    final result = await showModalBottomSheet<MealEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AddMealSheet(),
    );

    if (result != null) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      try {
        await _plannerService.addMeal(
          user.uid,
          _dateId,
          result,
        );
        _refreshMeals();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add meal: $e')),
        );
      }
    }
  }

  Future<void> _deleteMeal(String mealId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await _plannerService.deleteMeal(user.uid, _dateId, mealId);
      _refreshMeals();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete meal: $e')),
      );
    }
  }

  String _mealTypeLabel(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  IconData _mealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.free_breakfast;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.fastfood;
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
          child: FutureBuilder<List<MealEntry>>(
            future: _mealsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                      'Error loading meals: ${snapshot.error}'),
                );
              }
              final meals = snapshot.data ?? [];

              if (meals.isEmpty) {
                return const Center(
                  child: Text(
                    'No meals logged for this day.\nTap "+" to add one.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.builder(
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  return Dismissible(
                    key: ValueKey(meal.id ?? index),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      child: const Icon(Icons.delete,
                          color: Colors.white),
                    ),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete meal'),
                              content: const Text(
                                  'Are you sure you want to delete this meal?'),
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
                      if (meal.id != null) {
                        _deleteMeal(meal.id!);
                      }
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryTeal
                              .withOpacity(0.1),
                          child: Icon(
                            _mealTypeIcon(meal.mealType),
                            color: AppColors.primaryTeal,
                          ),
                        ),
                        title: Text(meal.name),
                        subtitle: Text(
                          '${_mealTypeLabel(meal.mealType)} • '
                          '${meal.calories} kcal • '
                          'P ${meal.protein}g • C ${meal.carbs}g • F ${meal.fat}g',
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FloatingActionButton.extended(
            onPressed: _openAddMealSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add Meal'),
          ),
        ),
      ],
    );
  }
}

class _AddMealSheet extends StatefulWidget {
  const _AddMealSheet();

  @override
  State<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<_AddMealSheet> {
  final _formKey = GlobalKey<FormState>();
  MealType _selectedMealType = MealType.breakfast;
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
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

    final meal = MealEntry(
      mealType: _selectedMealType,
      name: _nameController.text.trim(),
      calories: int.parse(_caloriesController.text.trim()),
      protein: int.parse(_proteinController.text.trim()),
      carbs: int.parse(_carbsController.text.trim()),
      fat: int.parse(_fatController.text.trim()),
    );

    Navigator.of(context).pop(meal);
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Meal',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<MealType>(
                    value: _selectedMealType,
                    items: const [
                      DropdownMenuItem(
                        value: MealType.breakfast,
                        child: Text('Breakfast'),
                      ),
                      DropdownMenuItem(
                        value: MealType.lunch,
                        child: Text('Lunch'),
                      ),
                      DropdownMenuItem(
                        value: MealType.dinner,
                        child: Text('Dinner'),
                      ),
                      DropdownMenuItem(
                        value: MealType.snack,
                        child: Text('Snack'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedMealType = value);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Meal type',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration:
                        const InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        _validateRequired(value, 'name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _caloriesController,
                    decoration:
                        const InputDecoration(labelText: 'Calories'),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, 'calories'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _proteinController,
                    decoration: const InputDecoration(
                        labelText: 'Protein (g)'),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, 'protein'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _carbsController,
                    decoration:
                        const InputDecoration(labelText: 'Carbs (g)'),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, 'carbs'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fatController,
                    decoration:
                        const InputDecoration(labelText: 'Fat (g)'),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, 'fat'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save meal'),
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
