import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/providers/app_providers.dart';
import 'package:lunaflow/widgets/cards/summary_card.dart';
import 'package:lunaflow/widgets/cards/cycle_overview_card.dart' as cycle_card;
import 'package:lunaflow/widgets/cards/mood_check_card.dart';
import 'package:lunaflow/widgets/cards/fitness_card.dart';
import 'package:lunaflow/widgets/common/custom_app_bar.dart';
import 'package:lunaflow/utils/date_utils.dart' as date_utils;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);
    final prediction = ref.watch(currentPredictionProvider);
    final todaysMood = ref.watch(todaysMoodProvider);
    final fitnessInsights = ref.watch(fitnessInsightsProvider);

    return Scaffold(
      backgroundColor: PastelColors.cream,
      appBar: CustomAppBar(
        title: _getGreeting(userProfile?.name),
        showProfilePicture: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await AppOperations.loadCycleData(ref);
          await AppOperations.loadUserProfile(ref);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date header
              Text(
                date_utils.DateUtils.formatFullDate(DateTime.now()),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: AppConstants.spacingS),
              
              // Today's Summary
              Text(
                'Today\'s Summary',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: AppConstants.spacingM),

              // Summary cards
              SummaryCard(
                prediction: prediction,
                todaysMood: todaysMood.value,
                fitnessData: fitnessInsights,
              ),
              const SizedBox(height: AppConstants.spacingL),

              // Quick Actions section
              Text(
                'Quick Check-ins',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: AppConstants.spacingM),

              // Mood check-in card
              MoodCheckCard(),
              const SizedBox(height: AppConstants.spacingM),

              // Current cycle overview
              if (prediction != null) ...[
                cycle_card.CycleOverviewCard(prediction: prediction),
                const SizedBox(height: AppConstants.spacingM),
              ],

              // Fitness card
              FitnessCard(insights: fitnessInsights),
              const SizedBox(height: AppConstants.spacingM),

              // Wellness tips section
              Text(
                'Wellness for You',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: AppConstants.spacingM),

              _buildWellnessTipsSection(ref),
              
              const SizedBox(height: AppConstants.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting(String? userName) {
    final hour = DateTime.now().hour;
    String greeting;

    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    if (userName != null && userName.isNotEmpty) {
      return '$greeting, $userName';
    }
    return greeting;
  }

  Widget _buildWellnessTipsSection(WidgetRef ref) {
    final wellnessTips = ref.watch(wellnessTipsProvider);
    
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: wellnessTips.length,
        itemBuilder: (context, index) {
          final tip = wellnessTips[index];
          return Container(
            width: 240,
            margin: EdgeInsets.only(
              right: index < wellnessTips.length - 1 ? AppConstants.spacingM : 0,
            ),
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
              padding: const EdgeInsets.all(AppConstants.spacingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppConstants.spacingS),
                        decoration: BoxDecoration(
                          color: PastelColors.lavender,
                          borderRadius: BorderRadius.circular(AppConstants.radiusS),
                        ),
                        child: Icon(
                          _getWellnessIcon(tip.type),
                          size: AppConstants.iconS,
                          color: PastelColors.charcoal,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingS),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tip.title,
                              style: AppTextStyles.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${tip.durationMinutes} min',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Expanded(
                    child: Text(
                      tip.description,
                      style: AppTextStyles.bodySmall,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getWellnessIcon(tip) {
    switch (tip.toString()) {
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
}