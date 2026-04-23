import 'package:flutter/material.dart';
import 'package:health_planner/models/onboarding_data.dart';
import 'package:health_planner/screens/onboarding/onboarding_step2_nutrition.dart';
import 'package:health_planner/widgets/common_button.dart';
import 'package:health_planner/widgets/common_text_field.dart';

class OnboardingStep1Personal extends StatefulWidget {
  final OnboardingData? initialData;

  const OnboardingStep1Personal({super.key, this.initialData});

  @override
  State<OnboardingStep1Personal> createState() =>
      _OnboardingStep1PersonalState();
}

class _OnboardingStep1PersonalState extends State<OnboardingStep1Personal> {
  final _formKey = GlobalKey<FormState>();

  final _birthDateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  DateTime? _selectedBirthDate;
  String? _selectedGender;

  final List<String> _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    if (data != null) {
      if (data.birthDate != null) {
        _selectedBirthDate = data.birthDate;
        _birthDateController.text =
            '${data.birthDate!.year}-${data.birthDate!.month.toString().padLeft(2, '0')}-${data.birthDate!.day.toString().padLeft(2, '0')}';
      }
      if (data.weightKg != null) {
        _weightController.text = data.weightKg!.toString();
      }
      if (data.heightCm != null) {
        _heightController.text = data.heightCm!.toString();
      }
      _selectedGender = data.gender;
    }
  }

  @override
  void dispose() {
    _birthDateController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate = _selectedBirthDate ?? DateTime(now.year - 25);
    final firstDate = DateTime(now.year - 100);
    final lastDate = DateTime(now.year - 10);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
        _birthDateController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  String? _validateBirthDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select your birth date.';
    }
    return null;
  }

  String? _validateGender(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select your gender.';
    }
    return null;
  }

  String? _validateNumberField(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $fieldLabel.';
    }
    final number = double.tryParse(value.trim());
    if (number == null || number <= 0) {
      return 'Please enter a valid $fieldLabel.';
    }
    return null;
  }

  void _goToNext() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final onboardingData = widget.initialData ?? OnboardingData();
    onboardingData.birthDate = _selectedBirthDate;
    onboardingData.gender = _selectedGender;
    onboardingData.weightKg =
        double.tryParse(_weightController.text.trim());
    onboardingData.heightCm =
        double.tryParse(_heightController.text.trim());

    setState(() => _isLoading = false);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OnboardingStep2Nutrition(
          onboardingData: onboardingData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal details'),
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
                  'Let\'s personalize your account',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Birth date',
                  controller: _birthDateController,
                  readOnly: true,
                  onTap: _pickBirthDate,
                  validator: _validateBirthDate,
                ),
                const SizedBox(height: 16),
                Text(
                  'Gender',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  items: _genders
                      .map(
                        (g) => DropdownMenuItem(
                          value: g,
                          child: Text(g),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                  validator: _validateGender,
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Weight (kg)',
                  controller: _weightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      _validateNumberField(value, 'weight'),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Height (cm)',
                  controller: _heightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      _validateNumberField(value, 'height'),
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
