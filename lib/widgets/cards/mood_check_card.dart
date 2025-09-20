import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/models/wellness_data.dart';
import 'package:lunaflow/providers/app_providers.dart';

class MoodCheckCard extends ConsumerStatefulWidget {
  const MoodCheckCard({super.key});

  @override
  ConsumerState<MoodCheckCard> createState() => _MoodCheckCardState();
}

class _MoodCheckCardState extends ConsumerState<MoodCheckCard> {
  MoodType? selectedMood;
  int energyLevel = 5;

  @override
  Widget build(BuildContext context) {
    final todaysMood = ref.watch(todaysMoodProvider);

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
        child: todaysMood.when(
          data: (moodEntry) => moodEntry != null
              ? _buildExistingMoodDisplay(moodEntry)
              : _buildMoodSelector(),
          loading: () => _buildLoadingState(),
          error: (_, __) => _buildMoodSelector(),
        ),
      ),
    );
  }

  Widget _buildExistingMoodDisplay(MoodEntry moodEntry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingS),
              decoration: BoxDecoration(
                color: PastelColors.teal.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Icon(
                Icons.check_circle,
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
                    'Today\'s Mood',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Already logged',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          decoration: BoxDecoration(
            color: PastelColors.lavender.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Row(
            children: [
              Text(
                moodEntry.mood.emoji,
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moodEntry.mood.displayName,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Energy level: ${moodEntry.energyLevel}/10',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showEditMoodDialog(moodEntry),
                style: TextButton.styleFrom(
                  foregroundColor: PastelColors.charcoal,
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
                ),
                child: const Text('Edit'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingS),
              decoration: BoxDecoration(
                color: PastelColors.pink.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Icon(
                Icons.sentiment_satisfied,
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
                    'How are you feeling?',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Quick mood check-in',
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
        
        // Quick mood options
        Wrap(
          spacing: AppConstants.spacingS,
          runSpacing: AppConstants.spacingS,
          children: [
            MoodType.happy,
            MoodType.calm,
            MoodType.tired,
            MoodType.stressed,
            MoodType.excited,
          ].map((mood) => _buildQuickMoodButton(mood)).toList(),
        ),
        
        const SizedBox(height: AppConstants.spacingM),
        
        Center(
          child: TextButton(
            onPressed: _showFullMoodSelector,
            style: TextButton.styleFrom(
              foregroundColor: PastelColors.charcoal,
              backgroundColor: PastelColors.lavender.withValues(alpha: 0.2),
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingL,
                vertical: AppConstants.spacingM,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
              ),
            ),
            child: const Text('More options'),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickMoodButton(MoodType mood) {
    return GestureDetector(
      onTap: () => _saveMoodEntry(mood, 5),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingM,
          vertical: AppConstants.spacingS,
        ),
        decoration: BoxDecoration(
          color: PastelColors.cream,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(
            color: PastelColors.teal.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mood.emoji,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: AppConstants.spacingXS),
            Text(
              mood.displayName,
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  void _showFullMoodSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildMoodBottomSheet(),
    );
  }

  Widget _buildMoodBottomSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusL),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            
            Text(
              'How are you feeling today?',
              style: AppTextStyles.headlineMedium,
            ),
            const SizedBox(height: AppConstants.spacingM),
            
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppConstants.spacingM,
                  mainAxisSpacing: AppConstants.spacingM,
                  childAspectRatio: 2.5,
                ),
                itemCount: MoodType.values.length,
                itemBuilder: (context, index) {
                  final mood = MoodType.values[index];
                  return _buildMoodOption(mood);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodOption(MoodType mood) {
    final isSelected = selectedMood == mood;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMood = mood;
        });
        Navigator.pop(context);
        _showEnergyLevelDialog();
      },
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: isSelected 
              ? PastelColors.lavender.withValues(alpha: 0.2)
              : Colors.grey[50],
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(
            color: isSelected 
                ? PastelColors.teal 
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              mood.emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: AppConstants.spacingS),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mood.displayName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    mood.description,
                    style: AppTextStyles.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEnergyLevelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Energy Level',
          style: AppTextStyles.titleLarge,
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How\'s your energy today?',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spacingL),
              
              Text(
                '$energyLevel/10',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
              
              Slider(
                value: energyLevel.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: PastelColors.teal,
                inactiveColor: PastelColors.teal.withValues(alpha: 0.3),
                onChanged: (value) {
                  setState(() {
                    energyLevel = value.round();
                  });
                },
              ),
              const SizedBox(height: AppConstants.spacingM),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Low', style: AppTextStyles.caption),
                  Text('High', style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (selectedMood != null) {
                _saveMoodEntry(selectedMood!, energyLevel);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: PastelColors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditMoodDialog(MoodEntry existingEntry) {
    selectedMood = existingEntry.mood;
    energyLevel = existingEntry.energyLevel;
    _showEnergyLevelDialog();
  }

  void _saveMoodEntry(MoodType mood, int energy) async {
    try {
      final entry = MoodEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        mood: mood,
        energyLevel: energy,
      );

      await AppOperations.addMoodEntry(ref, entry);
      ref.invalidate(todaysMoodProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mood logged! Feeling ${mood.displayName} today'),
            backgroundColor: PastelColors.teal,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save mood entry'),
            backgroundColor: PastelColors.errorColor,
          ),
        );
      }
    }
  }
}