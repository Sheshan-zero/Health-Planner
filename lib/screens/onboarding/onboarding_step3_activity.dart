import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_planner/models/health_goals.dart';
import 'package:health_planner/models/onboarding_data.dart';
import 'package:health_planner/models/user_profile.dart';
import 'package:health_planner/screens/home/home_screen.dart';
import 'package:health_planner/services/firestore_user_service.dart';
import 'package:health_planner/widgets/common_button.dart';
import 'package:health_planner/widgets/common_text_field.dart';

class OnboardingStep3Activity extends StatefulWidget {
  final OnboardingData onboardingData;

  const OnboardingStep3Activity({
    super.key,
    required this.onboardingData,
  });

  @override
  State<OnboardingStep3Activity> createState() =>
      _OnboardingStep3ActivityState();
}

class _OnboardingStep3ActivityState extends State<OnboardingStep3Activity> {
  final _formKey = GlobalKey<FormState>();

  final _waterController = TextEditingController();
  final _stepsController = TextEditingController();

  int? _selectedWorkoutsPerWeek;
  bool _isLoading = false;

  final List<int> _workoutOptions = [1, 2, 3, 4, 5, 6, 7];

  @override
  void initState() {
    super.initState();
    final data = widget.onboardingData;
    if (data.dailyWaterTargetLiters != null) {
      _waterController.text = data.dailyWaterTargetLiters.toString();
    }
    if (data.dailyStepGoal != null) {
      _stepsController.text = data.dailyStepGoal.toString();
    }
    _selectedWorkoutsPerWeek = data.weeklyWorkoutSessions;
  }

  @override
  void dispose() {
    _waterController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  String? _validateDoubleField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $label.';
    }
    final number = double.tryParse(value.trim());
    if (number == null || number <= 0) {
      return 'Please enter a valid $label.';
    }
    return null;
  }

  String? _validateIntField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $label.';
    }
    final number = int.tryParse(value.trim());
    if (number == null || number <= 0) {
      return 'Please enter a valid $label.';
    }
    return null;
  }

  String? _validateWorkouts(int? value) {
    if (value == null || value <= 0) {
      return 'Please select weekly workout sessions.';
    }
    return null;
  }

  Future<void> _finishOnboarding() async {
    if (!_formKey.currentState!.validate()) return;
    if (_validateWorkouts(_selectedWorkoutsPerWeek) != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select weekly workout sessions.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      widget.onboardingData.dailyWaterTargetLiters =
          double.tryParse(_waterController.text.trim());
      widget.onboardingData.dailyStepGoal =
          int.tryParse(_stepsController.text.trim());
      widget.onboardingData.weeklyWorkoutSessions =
          _selectedWorkoutsPerWeek;

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User is not logged in.');
      }

      final uid = user.uid;
      final userService = FirestoreUserService();

      // 1) Get existing profile (from signup)
      final existingProfile = await userService.getUserProfile(uid);

      // 2) Build updated profile with personal info collected in onboarding
      final updatedProfile = (existingProfile ??
              UserProfile(
                uid: uid,
                fullName: null,
                email: user.email,
              ))
          .copyWith(
        birthDate: widget.onboardingData.birthDate,
        gender: widget.onboardingData.gender,
        weightKg: widget.onboardingData.weightKg,
        heightCm: widget.onboardingData.heightCm,
        onboardingCompleted: true,
        updatedAt: DateTime.now(),
      );

      await userService.updateUserProfile(updatedProfile);

      // 3) Build health goals from onboarding data
      final goals = HealthGoals(
        dailyCaloriesTarget: widget.onboardingData.dailyCaloriesTarget,
        dailyProteinTarget: widget.onboardingData.dailyProteinTarget,
        dailyCarbTarget: widget.onboardingData.dailyCarbTarget,
        dailyFatTarget: widget.onboardingData.dailyFatTarget,
        dailyWaterTargetLiters: widget.onboardingData
            .dailyWaterTargetLiters,
        dailyStepGoal: widget.onboardingData.dailyStepGoal,
        weeklyWorkoutSessions:
            widget.onboardingData.weeklyWorkoutSessions,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await userService.saveHealthGoals(uid, goals);

      // 4) Mark onboarding complete flag (top-level boolean)
      await userService.markOnboardingComplete(uid);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Onboarding completed!')),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save onboarding: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity & water'),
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
                  label: 'Daily water limit (L)',
                  controller: _waterController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      _validateDoubleField(value, 'daily water limit'),
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: 'Daily step goal',
                  controller: _stepsController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: false),
                  validator: (value) =>
                      _validateIntField(value, 'step goal'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Weekly workout sessions',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedWorkoutsPerWeek,
                  items: _workoutOptions
                      .map(
                        (w) => DropdownMenuItem(
                          value: w,
                          child: Text('$w times per week'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWorkoutsPerWeek = value;
                    });
                  },
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Finish',
                  isLoading: _isLoading,
                  onPressed: _finishOnboarding,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
