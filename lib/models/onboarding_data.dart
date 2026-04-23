class OnboardingData {
  DateTime? birthDate;
  String? gender;
  double? weightKg;
  double? heightCm;

  int? dailyCaloriesTarget;
  int? dailyProteinTarget;
  int? dailyCarbTarget;
  int? dailyFatTarget;

  double? dailyWaterTargetLiters;
  int? dailyStepGoal;
  int? weeklyWorkoutSessions;

  OnboardingData({
    this.birthDate,
    this.gender,
    this.weightKg,
    this.heightCm,
    this.dailyCaloriesTarget,
    this.dailyProteinTarget,
    this.dailyCarbTarget,
    this.dailyFatTarget,
    this.dailyWaterTargetLiters,
    this.dailyStepGoal,
    this.weeklyWorkoutSessions,
  });
}
