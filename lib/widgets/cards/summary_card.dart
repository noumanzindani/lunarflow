import 'package:flutter/material.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/models/wellness_data.dart';

class SummaryCard extends StatelessWidget {
  final PredictionData? prediction;
  final MoodEntry? todaysMood;
  final Map<String, dynamic> fitnessData;

  const SummaryCard({
    super.key,
    this.prediction,
    this.todaysMood,
    required this.fitnessData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PastelColors.pink.withValues(alpha: 0.1),
            PastelColors.lavender.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(
          color: PastelColors.teal.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Day at a Glance',
              style: AppTextStyles.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    icon: Icons.calendar_month,
                    title: 'Cycle',
                    subtitle: _getCycleInfo(),
                    color: PastelColors.pink,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildSummaryItem(
                    icon: Icons.sentiment_satisfied,
                    title: 'Mood',
                    subtitle: todaysMood?.mood.displayName ?? 'Not logged',
                    color: PastelColors.teal,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    icon: Icons.fitness_center,
                    title: 'Activity',
                    subtitle: '${fitnessData['weeklyWorkouts'] ?? 0} workouts this week',
                    color: PastelColors.lavender,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildSummaryItem(
                    icon: Icons.local_fire_department,
                    title: 'Calories',
                    subtitle: '${fitnessData['totalCaloriesBurned'] ?? 0} kcal',
                    color: PastelColors.peach,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const SizedBox(width: AppConstants.spacingS),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            subtitle,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getCycleInfo() {
    if (prediction == null) return 'Not tracked';
    
    final daysUntilPeriod = prediction!.daysUntilNextPeriod;
    final currentPhase = prediction!.currentPhase;
    
    if (daysUntilPeriod == 0) {
      return 'Period today';
    } else if (daysUntilPeriod > 0) {
      return 'Period in $daysUntilPeriod days';
    } else {
      return currentPhase.displayName;
    }
  }
}