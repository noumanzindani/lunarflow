import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/widgets/common/custom_app_bar.dart';
import 'package:lunaflow/providers/app_providers.dart';

class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fitnessInsights = ref.watch(fitnessInsightsProvider);
    final recommendedWorkouts = ref.watch(recommendedWorkoutsProvider);

    return Scaffold(
      backgroundColor: PastelColors.cream,
      appBar: const CustomAppBar(
        title: 'Fitness & Health',
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weekly stats
            _buildWeeklyStats(fitnessInsights),
            const SizedBox(height: AppConstants.spacingL),
            
            // Recommended workouts
            _buildRecommendedWorkouts(recommendedWorkouts),
            const SizedBox(height: AppConstants.spacingL),
            
            // Quick health metrics
            _buildHealthMetrics(),
            const SizedBox(height: AppConstants.spacingL),
            
            // Fitness tips
            _buildFitnessTips(),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(Map<String, dynamic> insights) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Week',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingL),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Workouts',
                  '${insights['weeklyWorkouts'] ?? 0}',
                  Icons.fitness_center,
                  PastelColors.lavender,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Calories',
                  '${insights['totalCaloriesBurned'] ?? 0}',
                  Icons.local_fire_department,
                  PastelColors.peach,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Avg Duration',
                  '${insights['averageWorkoutDuration'] ?? 0}m',
                  Icons.timer,
                  PastelColors.teal,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Consistency',
                  '${((insights['consistencyScore'] ?? 0.0) * 100).round()}%',
                  Icons.trending_up,
                  PastelColors.mint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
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
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(
              icon,
              size: AppConstants.iconM,
              color: PastelColors.charcoal,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            value,
            style: AppTextStyles.headlineMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedWorkouts(List recommendedWorkouts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended for Today',
          style: AppTextStyles.headlineMedium,
        ),
        const SizedBox(height: AppConstants.spacingM),
        
        if (recommendedWorkouts.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.fitness_center_outlined,
                    size: AppConstants.iconXL,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  Text(
                    'No recommendations yet',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    'Track your cycle for personalized workouts',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: recommendedWorkouts.take(3).map((workout) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: _buildWorkoutCard(workout),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildWorkoutCard(workout) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingS),
                decoration: BoxDecoration(
                  color: _getWorkoutTypeColor(workout.type),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Icon(
                  _getWorkoutTypeIcon(workout.type),
                  size: AppConstants.iconM,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: AppTextStyles.titleLarge,
                    ),
                    Text(
                      '${workout.durationMinutes} min • ${workout.caloriesBurned} kcal',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.play_circle_outline,
                size: AppConstants.iconL,
                color: PastelColors.teal,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Text(
            workout.description,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          if (workout.benefits.isNotEmpty) ...[
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: workout.benefits.take(3).map((benefit) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingM,
                    vertical: AppConstants.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: PastelColors.lavender.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: Text(
                    benefit,
                    style: AppTextStyles.caption,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHealthMetrics() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Metrics',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingL),
          
          Row(
            children: [
              Expanded(
                child: _buildMetricButton(
                  'Weight',
                  Icons.monitor_weight,
                  PastelColors.pink,
                  () => _showWeightDialog(),
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _buildMetricButton(
                  'Sleep',
                  Icons.bedtime,
                  PastelColors.lavender,
                  () => _showSleepDialog(),
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _buildMetricButton(
                  'Water',
                  Icons.local_drink,
                  PastelColors.teal,
                  () => _showWaterDialog(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: AppConstants.iconL,
              color: color,
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              title,
              style: AppTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFitnessTips() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fitness Tips',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildTipItem(
            'Stay Hydrated',
            'Drink water before, during, and after workouts to maintain optimal performance.',
            Icons.local_drink,
            PastelColors.teal,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildTipItem(
            'Listen to Your Body',
            'Adjust workout intensity based on your cycle phase and energy levels.',
            Icons.favorite,
            PastelColors.pink,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildTipItem(
            'Get Enough Rest',
            'Aim for 7-9 hours of sleep to support recovery and performance.',
            Icons.bedtime,
            PastelColors.lavender,
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(String title, String description, IconData icon, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingS),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Icon(
            icon,
            size: AppConstants.iconS,
            color: PastelColors.charcoal,
          ),
        ),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                description,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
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

  void _showWeightDialog() {
    // TODO: Implement weight tracking dialog
  }

  void _showSleepDialog() {
    // TODO: Implement sleep tracking dialog
  }

  void _showWaterDialog() {
    // TODO: Implement water tracking dialog
  }
}