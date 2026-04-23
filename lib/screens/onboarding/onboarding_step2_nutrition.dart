import 'package:flutter/material.dart';
import 'package:health_planner/models/onboarding_data.dart';
import 'package:health_planner/screens/onboarding/onboarding_step3_activity.dart';
import 'package:health_planner/widgets/common_button.dart';
import 'package:health_planner/widgets/common_text_field.dart';

class OnboardingStep2Nutrition extends StatefulWidget {
  final OnboardingData onboardingData;

  const OnboardingStep2Nutrition({
    super.key,
    required this.onboardingData,
  });

  @override
  State<OnboardingStep2Nutrition> createState() =>
      _OnboardingStep2NutritionState();
}

class _OnboardingStep2NutritionState extends State<OnboardingStep2Nutrition> {
  final _formKey = GlobalKey<FormState>();

  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbController = TextEditingController();
  final _fatController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.onboardingData;
    if (data.dailyCaloriesTarget != null) {
      _caloriesController.text = data.dailyCaloriesTarget.toString();
    }
    if (data.dailyProteinTarget != null) {
      _proteinController.text = data.dailyProteinTarget.toString();
    }
    if (data.dailyCarbTarget != null) {
      _carbController.text = data.dailyCarbTarget.toString();
    }
    if (data.dailyFatTarget != null) {
      _fatController.text = data.dailyFatTarget.toString();
    }
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  String? _validateIntField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $label target.';
    }
    final number = int.tryParse(value.trim());
    if (number == null || number <= 0) {
      return 'Please enter a valid $label target.';
    }
    return null;
  }

  void _goToNext() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    widget.onboardingData.dailyCaloriesTarget =
        int.tryParse(_caloriesController.text.trim());
    widget.onboardingData.dailyProteinTarget =
        int.tryParse(_proteinController.text.trim());
    widget.onboardingData.dailyCarbTarget =
        int.tryParse(_carbController.text.trim());
    widget.onboardingData.dailyFatTarget =
        int.tryParse(_fatController.text.trim());

    setState(() => _isLoading = false);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OnboardingStep3Activity(
          onboardingData: widget.onboardingData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition goals'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Set your daily health goals',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Daily calories target',
                  controller: _caloriesController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  validator: (value) =>
                      _validateIntField(value, 'calories'),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Daily protein target (g)',
                  controller: _proteinController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  validator: (value) =>
                      _validateIntField(value, 'protein'),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Daily carbs target (g)',
                  controller: _carbController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  validator: (value) => _validateIntField(value, 'carbs'),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Daily fats target (g)',
                  controller: _fatController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  validator: (value) => _validateIntField(value, 'fats'),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Continue',
                  isLoading: _isLoading,
                  onPressed: _goToNext,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
