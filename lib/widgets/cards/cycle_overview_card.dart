import 'package:flutter/material.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/utils/date_utils.dart' as date_utils;

class CycleOverviewCard extends StatelessWidget {
  final PredictionData prediction;

  const CycleOverviewCard({
    super.key,
    required this.prediction,
  });

  @override
  Widget build(BuildContext context) {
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
                    color: _getPhaseColor(prediction.currentPhase).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  ),
                  child: Icon(
                    _getPhaseIcon(prediction.currentPhase),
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
                        'Current Phase',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        prediction.currentPhase.displayName,
                        style: AppTextStyles.headlineMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingL),
            
            // Progress indicator
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _calculateProgress(),
                child: Container(
                  decoration: BoxDecoration(
                    color: _getPhaseColor(prediction.currentPhase),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),

            // Key dates
            Row(
              children: [
                Expanded(
                  child: _buildDateInfo(
                    'Next Period',
                    prediction.nextPeriodDate,
                    Icons.water_drop,
                    PastelColors.pink,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildDateInfo(
                    'Ovulation',
                    prediction.ovulationDate,
                    Icons.favorite,
                    PastelColors.teal,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Fertile window info
            if (_isInFertileWindow()) ...[
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: PastelColors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                  border: Border.all(
                    color: PastelColors.teal.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: AppConstants.iconS,
                      color: PastelColors.charcoal,
                    ),
                    const SizedBox(width: AppConstants.spacingS),
                    Expanded(
                      child: Text(
                        'You\'re in your fertile window',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              _buildPhaseDescription(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, DateTime date, IconData icon, Color color) {
    final daysUntil = date_utils.DateUtils.getDaysUntil(date);
    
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: AppConstants.iconXS,
                color: PastelColors.charcoal,
              ),
              const SizedBox(width: AppConstants.spacingXS),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            date_utils.DateUtils.formatShortDate(date),
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            daysUntil == 0 
                ? 'Today' 
                : daysUntil > 0 
                    ? 'In $daysUntil days'
                    : '${-daysUntil} days ago',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseDescription() {
    final description = _getPhaseDescription(prediction.currentPhase);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Text(
        description,
        style: AppTextStyles.bodyMedium.copyWith(
          color: Colors.grey[700],
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Color _getPhaseColor(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return PastelColors.pink;
      case CyclePhase.follicular:
        return PastelColors.lavender;
      case CyclePhase.ovulation:
        return PastelColors.teal;
      case CyclePhase.luteal:
        return PastelColors.mint;
    }
  }

  IconData _getPhaseIcon(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return Icons.water_drop;
      case CyclePhase.follicular:
        return Icons.eco;
      case CyclePhase.ovulation:
        return Icons.favorite;
      case CyclePhase.luteal:
        return Icons.brightness_2;
    }
  }

  String _getPhaseDescription(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Rest and recharge. Focus on gentle activities and self-care.';
      case CyclePhase.follicular:
        return 'Rising energy! Great time for new projects and challenging workouts.';
      case CyclePhase.ovulation:
        return 'Peak energy and confidence. Perfect for social activities and intense workouts.';
      case CyclePhase.luteal:
        return 'Winding down. Focus on completing tasks and nurturing activities.';
    }
  }

  bool _isInFertileWindow() {
    final now = DateTime.now();
    return now.isAfter(prediction.fertileWindowStart) && 
           now.isBefore(prediction.fertileWindowEnd);
  }

  double _calculateProgress() {
    // Simplified progress calculation based on current phase
    switch (prediction.currentPhase) {
      case CyclePhase.menstrual:
        return 0.1;
      case CyclePhase.follicular:
        return 0.4;
      case CyclePhase.ovulation:
        return 0.7;
      case CyclePhase.luteal:
        return 0.9;
    }
  }
}