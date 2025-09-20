import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/models/wellness_data.dart';
import 'package:lunaflow/models/fitness_data.dart';
import 'package:lunaflow/models/user_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// User profile provider
final userProfileProvider = StateProvider<UserProfile?>((ref) => null);

// Cycle data provider
final cycleDataProvider = StateProvider<List<CycleData>>((ref) => []);

// Mood entries provider
final moodEntriesProvider = StateProvider<List<MoodEntry>>((ref) => []);

// Health metrics provider
final healthMetricsProvider = StateProvider<List<HealthMetrics>>((ref) => []);

// Workouts provider
final workoutsProvider = StateProvider<List<WorkoutData>>((ref) => []);

// Latest cycle data provider
final latestCycleProvider = FutureProvider<CycleData?>((ref) async {
  return await StorageService.getLatestCycleData();
});

// Today's mood provider
final todaysMoodProvider = FutureProvider<MoodEntry?>((ref) async {
  return await StorageService.getTodaysMoodEntry();
});

// Current predictions provider
final currentPredictionProvider = Provider<PredictionData?>((ref) {
  final cycleDataList = ref.watch(cycleDataProvider);
  if (cycleDataList.isEmpty) return null;
  
  final latestCycle = cycleDataList.first;
  final now = DateTime.now();
  final daysUntilNextPeriod = latestCycle.nextPeriodDate.difference(now).inDays;
  
  return PredictionData(
    nextPeriodDate: latestCycle.nextPeriodDate,
    ovulationDate: latestCycle.ovulationDate,
    fertileWindowStart: latestCycle.fertileWindowStart,
    fertileWindowEnd: latestCycle.fertileWindowEnd,
    currentPhase: latestCycle.getCurrentPhase(),
    daysUntilNextPeriod: daysUntilNextPeriod > 0 ? daysUntilNextPeriod : 0,
  );
});

// Recommended workouts provider
final recommendedWorkoutsProvider = Provider<List<WorkoutData>>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  final currentPhase = prediction?.currentPhase ?? CyclePhase.follicular;
  
  return getWorkoutsForPhase(currentPhase);
});

// Wellness tips provider
final wellnessTipsProvider = Provider<List<WellnessTip>>((ref) {
  return [
    const WellnessTip(
      id: '1',
      title: '4-7-8 Breathing Exercise',
      description: 'Inhale for 4 counts, hold for 7 counts, exhale for 8 counts. Repeat 3-4 times for instant calm.',
      type: WellnessTipType.breathing,
      benefits: ['Reduces anxiety', 'Improves sleep', 'Lowers stress'],
      durationMinutes: 3,
    ),
    const WellnessTip(
      id: '2',
      title: 'Gentle Morning Stretch',
      description: 'Start your day with gentle neck rolls, shoulder shrugs, and cat-cow stretches.',
      type: WellnessTipType.stretching,
      benefits: ['Improves flexibility', 'Reduces tension', 'Energizes body'],
      durationMinutes: 10,
    ),
    const WellnessTip(
      id: '3',
      title: 'Mindful Check-in',
      description: 'Take a moment to notice how you feel physically and emotionally without judgment.',
      type: WellnessTipType.meditation,
      benefits: ['Increases awareness', 'Reduces stress', 'Improves mood'],
      durationMinutes: 5,
    ),
    const WellnessTip(
      id: '4',
      title: 'Hydration Reminder',
      description: 'Drink a glass of water and notice how it feels. Stay hydrated throughout your cycle.',
      type: WellnessTipType.nutrition,
      benefits: ['Improves energy', 'Supports skin health', 'Aids circulation'],
      durationMinutes: 1,
    ),
    const WellnessTip(
      id: '5',
      title: 'Self-Care Ritual',
      description: 'Take a warm bath, practice skincare, or do something special just for you.',
      type: WellnessTipType.selfcare,
      benefits: ['Boosts mood', 'Promotes relaxation', 'Shows self-love'],
      durationMinutes: 20,
    ),
  ];
});

// Fitness insights provider
final fitnessInsightsProvider = Provider<Map<String, dynamic>>((ref) {
  final workouts = ref.watch(workoutsProvider);
  
  if (workouts.isEmpty) {
    return {
      'weeklyWorkouts': 0,
      'totalCaloriesBurned': 0,
      'averageWorkoutDuration': 0,
      'favoriteWorkoutType': WorkoutType.yoga,
      'consistencyScore': 0.0,
    };
  }

  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  
  final recentWorkouts = workouts.where((w) => w.date.isAfter(weekAgo)).toList();
  final totalCalories = recentWorkouts.fold<int>(0, (sum, workout) => sum + workout.caloriesBurned);
  final avgDuration = recentWorkouts.isEmpty ? 0.0 : 
      recentWorkouts.map((w) => w.durationMinutes).reduce((a, b) => a + b) / recentWorkouts.length;

  return {
    'weeklyWorkouts': recentWorkouts.length,
    'totalCaloriesBurned': totalCalories,
    'averageWorkoutDuration': avgDuration.round(),
    'favoriteWorkoutType': WorkoutType.yoga,
    'consistencyScore': 0.75,
  };
});

// Mood insights provider
final moodInsightsProvider = Provider<Map<String, dynamic>>((ref) {
  final moodEntries = ref.watch(moodEntriesProvider);
  
  if (moodEntries.length < 7) {
    return {
      'averageEnergyLevel': 5.0,
      'mostCommonMood': MoodType.neutral,
      'moodTrend': 'stable',
      'weeklyStats': <String, int>{},
    };
  }

  final recentEntries = moodEntries.take(30).toList();
  final avgEnergy = recentEntries.map((e) => e.energyLevel).reduce((a, b) => a + b) / recentEntries.length;
  
  return {
    'averageEnergyLevel': avgEnergy,
    'mostCommonMood': MoodType.neutral,
    'moodTrend': 'stable',
    'weeklyStats': <String, int>{},
  };
});

// User onboarding status provider
final isOnboardingCompleteProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile?.isProfileComplete ?? false;
});

// User BMI category provider
final userBMIProvider = Provider<String>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile?.bmiCategory ?? 'Unknown';
});

// Helper function to get workouts for specific cycle phase
List<WorkoutData> getWorkoutsForPhase(CyclePhase phase) {
  final baseWorkouts = <WorkoutData>[];
  final now = DateTime.now();

  switch (phase) {
    case CyclePhase.menstrual:
      baseWorkouts.addAll([
        WorkoutData(
          id: 'menstrual_1',
          name: 'Gentle Yoga Flow',
          type: WorkoutType.yoga,
          durationMinutes: 20,
          caloriesBurned: 80,
          date: now,
          recommendedFor: CyclePhase.menstrual,
          description: 'Gentle poses to ease cramps and promote relaxation',
          benefits: ['Reduces cramps', 'Improves mood', 'Increases flexibility'],
        ),
        WorkoutData(
          id: 'menstrual_2',
          name: 'Restorative Stretching',
          type: WorkoutType.stretching,
          durationMinutes: 15,
          caloriesBurned: 45,
          date: now,
          recommendedFor: CyclePhase.menstrual,
          description: 'Gentle stretches to release tension and promote comfort',
          benefits: ['Relieves tension', 'Improves circulation', 'Promotes relaxation'],
        ),
      ]);
      break;
      
    case CyclePhase.follicular:
      baseWorkouts.addAll([
        WorkoutData(
          id: 'follicular_1',
          name: 'Energizing Cardio',
          type: WorkoutType.cardio,
          durationMinutes: 30,
          caloriesBurned: 250,
          date: now,
          recommendedFor: CyclePhase.follicular,
          description: 'High-energy cardio to boost metabolism and mood',
          benefits: ['Boosts energy', 'Improves cardiovascular health', 'Burns calories'],
        ),
      ]);
      break;
      
    case CyclePhase.ovulation:
      baseWorkouts.addAll([
        WorkoutData(
          id: 'ovulation_1',
          name: 'HIIT Training',
          type: WorkoutType.cardio,
          durationMinutes: 25,
          caloriesBurned: 300,
          date: now,
          recommendedFor: CyclePhase.ovulation,
          description: 'High-intensity intervals for peak performance',
          benefits: ['Maximizes calorie burn', 'Improves endurance', 'Boosts metabolism'],
        ),
      ]);
      break;
      
    case CyclePhase.luteal:
      baseWorkouts.addAll([
        WorkoutData(
          id: 'luteal_1',
          name: 'Pilates Core',
          type: WorkoutType.pilates,
          durationMinutes: 30,
          caloriesBurned: 150,
          date: now,
          recommendedFor: CyclePhase.luteal,
          description: 'Core-focused pilates for stability and strength',
          benefits: ['Strengthens core', 'Improves posture', 'Reduces bloating'],
        ),
      ]);
      break;
  }

  return baseWorkouts;
}

// Helper functions for operations
class AppOperations {
  static Future<void> loadUserProfile(WidgetRef ref) async {
    try {
      final profile = StorageService.getUserProfile();
      ref.read(userProfileProvider.notifier).state = profile;
    } catch (e) {
      ref.read(userProfileProvider.notifier).state = null;
    }
  }

  static Future<void> addMoodEntry(WidgetRef ref, MoodEntry entry) async {
    try {
      await StorageService.saveMoodEntry(entry);
      final currentEntries = ref.read(moodEntriesProvider);
      ref.read(moodEntriesProvider.notifier).state = [entry, ...currentEntries];
    } catch (e) {
      throw Exception('Failed to save mood entry');
    }
  }

  static Future<void> loadCycleData(WidgetRef ref) async {
    try {
      final cycleData = await StorageService.getAllCycleData();
      ref.read(cycleDataProvider.notifier).state = cycleData;
    } catch (e) {
      ref.read(cycleDataProvider.notifier).state = [];
    }
  }
}