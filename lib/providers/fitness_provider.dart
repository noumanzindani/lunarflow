import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lunaflow/models/fitness_data.dart';
import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/services/storage_service.dart';
import 'package:lunaflow/providers/cycle_provider.dart';

// Health metrics provider
final healthMetricsProvider = StateNotifierProvider<HealthMetricsNotifier, List<HealthMetrics>>((ref) {
  return HealthMetricsNotifier();
});

// Workouts provider
final workoutsProvider = StateNotifierProvider<WorkoutsNotifier, List<WorkoutData>>((ref) {
  return WorkoutsNotifier();
});

// Recommended workouts based on cycle phase
final recommendedWorkoutsProvider = Provider<List<WorkoutData>>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  final currentPhase = prediction?.currentPhase ?? CyclePhase.follicular;
  
  return getWorkoutsForPhase(currentPhase);
});

// Fitness insights provider
final fitnessInsightsProvider = Provider<Map<String, dynamic>>((ref) {
  final workouts = ref.watch(workoutsProvider);
  final healthMetrics = ref.watch(healthMetricsProvider);
  
  if (workouts.isEmpty && healthMetrics.isEmpty) {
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
  final avgDuration = recentWorkouts.isEmpty ? 0 : 
      recentWorkouts.map((w) => w.durationMinutes).reduce((a, b) => a + b) / recentWorkouts.length;

  // Find favorite workout type
  final workoutTypeCounts = <WorkoutType, int>{};
  for (final workout in workouts.take(30)) {
    workoutTypeCounts[workout.type] = (workoutTypeCounts[workout.type] ?? 0) + 1;
  }
  final favoriteType = workoutTypeCounts.entries.isEmpty 
      ? WorkoutType.yoga 
      : workoutTypeCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;

  // Calculate consistency score (workouts per week over last 4 weeks)
  double consistencyScore = 0.0;
  for (int i = 0; i < 4; i++) {
    final weekStart = now.subtract(Duration(days: (i + 1) * 7));
    final weekEnd = now.subtract(Duration(days: i * 7));
    final weekWorkouts = workouts.where((w) => 
        w.date.isAfter(weekStart) && w.date.isBefore(weekEnd)).length;
    consistencyScore += weekWorkouts > 0 ? 0.25 : 0.0;
  }

  return {
    'weeklyWorkouts': recentWorkouts.length,
    'totalCaloriesBurned': totalCalories,
    'averageWorkoutDuration': avgDuration.round(),
    'favoriteWorkoutType': favoriteType,
    'consistencyScore': consistencyScore,
  };
});

class HealthMetricsNotifier extends StateNotifier<List<HealthMetrics>> {
  HealthMetricsNotifier() : super([]) {
    _loadHealthMetrics();
  }

  Future<void> _loadHealthMetrics() async {
    try {
      final metrics = await StorageService.getHealthMetrics();
      state = metrics;
    } catch (e) {
      state = [];
    }
  }

  Future<void> addHealthMetrics(HealthMetrics metrics) async {
    try {
      await StorageService.saveHealthMetrics(metrics);
      
      // Remove any existing metrics for the same day and add new one
      final dateKey = DateTime(metrics.date.year, metrics.date.month, metrics.date.day);
      state = [
        metrics,
        ...state.where((existing) {
          final existingDateKey = DateTime(existing.date.year, existing.date.month, existing.date.day);
          return !existingDateKey.isAtSameMomentAs(dateKey);
        })
      ];
    } catch (e) {
      throw Exception('Failed to save health metrics');
    }
  }

  Future<void> updateHealthMetrics(HealthMetrics updatedMetrics) async {
    try {
      await StorageService.saveHealthMetrics(updatedMetrics);
      state = state.map((metrics) {
        return metrics.id == updatedMetrics.id ? updatedMetrics : metrics;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update health metrics');
    }
  }

  // Get latest weight entry
  HealthMetrics? getLatestWeight() {
    final entriesWithWeight = state.where((m) => m.weight != null).toList();
    return entriesWithWeight.isEmpty ? null : entriesWithWeight.first;
  }

  // Get weight trend
  String getWeightTrend() {
    final entriesWithWeight = state.where((m) => m.weight != null).take(10).toList();
    if (entriesWithWeight.length < 3) return 'stable';

    final recent = entriesWithWeight.take(3).map((m) => m.weight!).reduce((a, b) => a + b) / 3;
    final older = entriesWithWeight.skip(3).take(3).map((m) => m.weight!).reduce((a, b) => a + b) / 3;
    
    if (recent > older + 1) return 'increasing';
    if (recent < older - 1) return 'decreasing';
    return 'stable';
  }

  void refresh() {
    _loadHealthMetrics();
  }
}

class WorkoutsNotifier extends StateNotifier<List<WorkoutData>> {
  WorkoutsNotifier() : super([]) {
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    try {
      final workouts = await StorageService.getWorkouts();
      state = workouts;
    } catch (e) {
      state = [];
    }
  }

  Future<void> addWorkout(WorkoutData workout) async {
    try {
      await StorageService.saveWorkout(workout);
      state = [workout, ...state];
    } catch (e) {
      throw Exception('Failed to save workout');
    }
  }

  Future<void> updateWorkout(WorkoutData updatedWorkout) async {
    try {
      await StorageService.saveWorkout(updatedWorkout);
      state = state.map((workout) {
        return workout.id == updatedWorkout.id ? updatedWorkout : workout;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update workout');
    }
  }

  // Get workouts for a specific date range
  List<WorkoutData> getWorkoutsInRange(DateTime startDate, DateTime endDate) {
    return state.where((workout) {
      return workout.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             workout.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  void refresh() {
    _loadWorkouts();
  }
}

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
        WorkoutData(
          id: 'follicular_2',
          name: 'Power Yoga',
          type: WorkoutType.yoga,
          durationMinutes: 40,
          caloriesBurned: 200,
          date: now,
          recommendedFor: CyclePhase.follicular,
          description: 'Dynamic yoga flow to build strength and flexibility',
          benefits: ['Builds strength', 'Improves balance', 'Increases energy'],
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
        WorkoutData(
          id: 'ovulation_2',
          name: 'Strength Circuit',
          type: WorkoutType.strength,
          durationMinutes: 35,
          caloriesBurned: 220,
          date: now,
          recommendedFor: CyclePhase.ovulation,
          description: 'Full-body strength training at peak energy levels',
          benefits: ['Builds muscle', 'Improves bone density', 'Increases strength'],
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
        WorkoutData(
          id: 'luteal_2',
          name: 'Mindful Walking',
          type: WorkoutType.walking,
          durationMinutes: 45,
          caloriesBurned: 180,
          date: now,
          recommendedFor: CyclePhase.luteal,
          description: 'Peaceful walk to reduce stress and maintain activity',
          benefits: ['Reduces stress', 'Improves mood', 'Maintains fitness'],
        ),
      ]);
      break;
  }

  return baseWorkouts;
}