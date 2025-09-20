import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/providers/app_providers.dart';

class FitnessCard extends ConsumerWidget {
  final Map<String, dynamic> insights;

  const FitnessCard({
    super.key,
    required this.insights,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendedWorkouts = ref.watch(recommendedWorkoutsProvider);
    final weeklyWorkouts = insights['weeklyWorkouts'] ?? 0;
    final totalCalories = insights['totalCaloriesBurned'] ?? 0;
    final consistencyScore = insights['consistencyScore'] ?? 0.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingS),
                  decoration: BoxDecoration(
                    color: PastelColors.lavender.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    size: AppConstants.iconM,
                    color: PastelColors.charcoal,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fitness Activity',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'This week\'s progress',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingL),

            // Weekly stats
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Workouts',
                    '$weeklyWorkouts',
                    Icons.directions_run,
                    PastelColors.teal,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildStatItem(
                    'Calories',
                    '$totalCalories',
                    Icons.local_fire_department,
                    PastelColors.peach,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildStatItem(
                    'Streak',
                    '${(consistencyScore * 4).round()}w',
                    Icons.timeline,
                    PastelColors.mint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingL),

            // Recommended workouts section
            if (recommendedWorkouts.isNotEmpty) ...[
              Text(
                'Recommended for You',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
              
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: recommendedWorkouts.length.clamp(0, 3),
                  itemBuilder: (context, index) {
                    final workout = recommendedWorkouts[index];
                    return Container(
                      width: 200,
                      margin: EdgeInsets.only(
                        right: index < recommendedWorkouts.length - 1 
                            ? AppConstants.spacingM : 0,
                      ),
                      padding: const EdgeInsets.all(AppConstants.spacingM),
                      decoration: BoxDecoration(
                        color: PastelColors.cream,
                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                        border: Border.all(
                          color: PastelColors.teal.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppConstants.spacingXS),
                                decoration: BoxDecoration(
                                  color: _getWorkoutTypeColor(workout.type),
                                  borderRadius: BorderRadius.circular(AppConstants.radiusXS),
                                ),
                                child: Icon(
                                  _getWorkoutTypeIcon(workout.type),
                                  size: AppConstants.iconXS,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingS),
                              Expanded(
                                child: Text(
                                  workout.name,
                                  style: AppTextStyles.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingS),
                          Text(
                            '${workout.durationMinutes} min • ${workout.caloriesBurned} kcal',
                            style: AppTextStyles.caption,
                          ),
                          const Spacer(),
                          Text(
                            workout.description,
                            style: AppTextStyles.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: AppConstants.iconS,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: AppConstants.spacingS),
                    Expanded(
                      child: Text(
                        'Track your cycle to get personalized workout recommendations!',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingXS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppConstants.radiusXS),
            ),
            child: Icon(
              icon,
              size: AppConstants.iconXS,
              color: PastelColors.charcoal,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getWorkoutTypeColor(workoutType) {
    switch (workoutType.toString()) {
      case 'WorkoutType.yoga':
        return PastelColors.lavender;
      case 'WorkoutType.cardio':
        return PastelColors.teal;
      case 'WorkoutType.strength':
        return PastelColors.pink;
      case 'WorkoutType.pilates':
        return PastelColors.mint;
      default:
        return PastelColors.peach;
    }
  }

  IconData _getWorkoutTypeIcon(workoutType) {
    switch (workoutType.toString()) {
      case 'WorkoutType.yoga':
        return Icons.self_improvement;
      case 'WorkoutType.cardio':
        return Icons.directions_run;
      case 'WorkoutType.strength':
        return Icons.fitness_center;
      case 'WorkoutType.pilates':
        return Icons.accessibility_new;
      case 'WorkoutType.walking':
        return Icons.directions_walk;
      case 'WorkoutType.swimming':
        return Icons.pool;
      case 'WorkoutType.stretching':
        return Icons.accessibility;
      default:
        return Icons.sports_gymnastics;
    }
  }
}