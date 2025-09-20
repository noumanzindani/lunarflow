import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/widgets/common/custom_app_bar.dart';
import 'package:lunaflow/providers/app_providers.dart';

class WellnessScreen extends ConsumerWidget {
  const WellnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodInsights = ref.watch(moodInsightsProvider);
    final wellnessTips = ref.watch(wellnessTipsProvider);
    // final todaysMood = ref.watch(todaysMoodProvider);

    return Scaffold(
      backgroundColor: PastelColors.cream,
      appBar: const CustomAppBar(
        title: 'Wellness',
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood insights
            _buildMoodInsights(moodInsights),
            const SizedBox(height: AppConstants.spacingL),
            
            // Wellness activities
            _buildWellnessActivities(wellnessTips),
            const SizedBox(height: AppConstants.spacingL),
            
            // Mindfulness section
            _buildMindfulnessSection(),
            const SizedBox(height: AppConstants.spacingL),
            
            // Self-care reminders
            _buildSelfCareSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodInsights(Map<String, dynamic> insights) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PastelColors.lavender.withValues(alpha: 0.1),
            PastelColors.mint.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(
          color: PastelColors.lavender.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mood Insights',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingL),
          
          Row(
            children: [
              Expanded(
                child: _buildInsightCard(
                  'Energy Level',
                  '${(insights['averageEnergyLevel'] ?? 5.0).toStringAsFixed(1)}/10',
                  Icons.battery_charging_full,
                  PastelColors.teal,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _buildInsightCard(
                  'Most Common',
                  (insights['mostCommonMood']?.displayName ?? 'Neutral'),
                  Icons.sentiment_satisfied,
                  PastelColors.pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Row(
              children: [
                Icon(
                  _getTrendIcon(insights['moodTrend'] ?? 'stable'),
                  size: AppConstants.iconS,
                  color: _getTrendColor(insights['moodTrend'] ?? 'stable'),
                ),
                const SizedBox(width: AppConstants.spacingS),
                Text(
                  'Mood trend: ${_getTrendText(insights['moodTrend'] ?? 'stable')}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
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
              color: color.withValues(alpha: 0.2),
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
            style: AppTextStyles.titleLarge.copyWith(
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

  Widget _buildWellnessActivities(List wellnessTips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wellness Activities',
          style: AppTextStyles.headlineMedium,
        ),
        const SizedBox(height: AppConstants.spacingM),
        
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppConstants.spacingM,
            mainAxisSpacing: AppConstants.spacingM,
            childAspectRatio: 1.2,
          ),
          itemCount: wellnessTips.length.clamp(0, 6),
          itemBuilder: (context, index) {
            final tip = wellnessTips[index];
            return _buildWellnessCard(tip);
          },
        ),
      ],
    );
  }

  Widget _buildWellnessCard(tip) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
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
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              color: _getTipTypeColor(tip.type),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(
              _getTipTypeIcon(tip.type),
              size: AppConstants.iconM,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          
          Text(
            tip.title,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppConstants.spacingXS),
          
          Text(
            '${tip.durationMinutes} min',
            style: AppTextStyles.caption.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const Spacer(),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _startWellnessActivity(tip),
              style: ElevatedButton.styleFrom(
                backgroundColor: _getTipTypeColor(tip.type),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingS),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                elevation: 0,
              ),
              child: const Text('Start'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMindfulnessSection() {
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
            'Mindfulness Moment',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            decoration: BoxDecoration(
              color: PastelColors.mint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.self_improvement,
                  size: AppConstants.iconXL,
                  color: PastelColors.teal,
                ),
                const SizedBox(height: AppConstants.spacingM),
                
                Text(
                  'Take a Deep Breath',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingS),
                
                Text(
                  'Pause for a moment and take three deep breaths. Notice how you feel right now.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingL),
                
                ElevatedButton(
                  onPressed: _startBreathingExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PastelColors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingL,
                      vertical: AppConstants.spacingM,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                    ),
                  ),
                  child: const Text('Start Breathing'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelfCareSection() {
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
            'Self-Care Reminders',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildReminderItem(
            'Stay Hydrated',
            'Drink a glass of water',
            Icons.local_drink,
            PastelColors.teal,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildReminderItem(
            'Move Your Body',
            'Take a 5-minute walk or stretch',
            Icons.directions_walk,
            PastelColors.lavender,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          _buildReminderItem(
            'Practice Gratitude',
            'Think of three things you\'re grateful for',
            Icons.favorite,
            PastelColors.pink,
          ),
        ],
      ),
    );
  }

  Widget _buildReminderItem(String title, String description, IconData icon, Color color) {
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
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
                Text(
                  description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          Icon(
            Icons.check_circle_outline,
            size: AppConstants.iconM,
            color: color,
          ),
        ],
      ),
    );
  }

  Color _getTipTypeColor(tipType) {
    switch (tipType.toString()) {
      case 'WellnessTipType.breathing':
        return PastelColors.teal;
      case 'WellnessTipType.meditation':
        return PastelColors.lavender;
      case 'WellnessTipType.stretching':
        return PastelColors.mint;
      case 'WellnessTipType.nutrition':
        return PastelColors.peach;
      case 'WellnessTipType.selfcare':
        return PastelColors.pink;
      case 'WellnessTipType.sleep':
        return PastelColors.lavender;
      default:
        return PastelColors.teal;
    }
  }

  IconData _getTipTypeIcon(tipType) {
    switch (tipType.toString()) {
      case 'WellnessTipType.breathing':
        return Icons.air;
      case 'WellnessTipType.meditation':
        return Icons.self_improvement;
      case 'WellnessTipType.stretching':
        return Icons.accessibility_new;
      case 'WellnessTipType.nutrition':
        return Icons.restaurant;
      case 'WellnessTipType.selfcare':
        return Icons.spa;
      case 'WellnessTipType.sleep':
        return Icons.bedtime;
      default:
        return Icons.favorite;
    }
  }

  IconData _getTrendIcon(String trend) {
    switch (trend) {
      case 'improving':
        return Icons.trending_up;
      case 'declining':
        return Icons.trending_down;
      default:
        return Icons.trending_flat;
    }
  }

  Color _getTrendColor(String trend) {
    switch (trend) {
      case 'improving':
        return PastelColors.successColor;
      case 'declining':
        return PastelColors.warningColor;
      default:
        return Colors.grey;
    }
  }

  String _getTrendText(String trend) {
    switch (trend) {
      case 'improving':
        return 'improving';
      case 'declining':
        return 'needs attention';
      default:
        return 'stable';
    }
  }

  void _startWellnessActivity(tip) {
    // TODO: Implement wellness activity start
  }

  void _startBreathingExercise() {
    // TODO: Implement breathing exercise
  }
}