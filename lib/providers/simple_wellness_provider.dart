import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lunaflow/models/wellness_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// Mood entries provider
final moodEntriesProvider = StateProvider<List<MoodEntry>>((ref) => []);

// Today's mood provider
final todaysMoodProvider = FutureProvider<MoodEntry?>((ref) async {
  return await StorageService.getTodaysMoodEntry();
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
    const WellnessTip(
      id: '6',
      title: 'Sleep Hygiene',
      description: 'Create a calming bedtime routine. Dim lights, avoid screens, practice gratitude.',
      type: WellnessTipType.sleep,
      benefits: ['Better sleep quality', 'Reduces stress', 'Improves mood'],
      durationMinutes: 15,
    ),
  ];
});

// Symptom logs provider
final symptomLogsProvider = StateProvider<List<SymptomLog>>((ref) => []);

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
  
  // Calculate average energy level
  final avgEnergy = recentEntries.map((e) => e.energyLevel).reduce((a, b) => a + b) / recentEntries.length;
  
  // Find most common mood
  final moodCounts = <MoodType, int>{};
  for (final entry in recentEntries) {
    moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
  }
  final mostCommonMood = moodCounts.entries.isEmpty 
      ? MoodType.neutral 
      : moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  
  // Calculate trend
  String moodTrend = 'stable';
  if (recentEntries.length >= 14) {
    final recentWeek = recentEntries.take(7).map((e) => e.energyLevel).reduce((a, b) => a + b) / 7;
    final previousWeek = recentEntries.skip(7).take(7).map((e) => e.energyLevel).reduce((a, b) => a + b) / 7;
    
    if (recentWeek > previousWeek + 0.5) {
      moodTrend = 'improving';
    } else if (recentWeek < previousWeek - 0.5) {
      moodTrend = 'declining';
    }
  }

  // Weekly stats
  final weeklyStats = <String, int>{};
  for (final entry in recentEntries.take(7)) {
    final dayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][entry.date.weekday - 1];
    weeklyStats[dayName] = entry.energyLevel;
  }

  return {
    'averageEnergyLevel': avgEnergy,
    'mostCommonMood': mostCommonMood,
    'moodTrend': moodTrend,
    'weeklyStats': weeklyStats,
  };
});

// Helper providers for wellness operations
final wellnessOperationsProvider = Provider((ref) => WellnessOperations(ref));

class WellnessOperations {
  final Ref ref;
  
  WellnessOperations(this.ref);
  
  Future<void> loadMoodEntries() async {
    try {
      final entries = await StorageService.getMoodEntries();
      ref.read(moodEntriesProvider.notifier).state = entries;
    } catch (e) {
      ref.read(moodEntriesProvider.notifier).state = [];
    }
  }

  Future<void> addMoodEntry(MoodEntry entry) async {
    try {
      await StorageService.saveMoodEntry(entry);
      
      // Remove any existing entry for the same day and add new one
      final currentEntries = ref.read(moodEntriesProvider);
      final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
      
      final filteredEntries = currentEntries.where((existing) {
        final existingDateKey = DateTime(existing.date.year, existing.date.month, existing.date.day);
        return !existingDateKey.isAtSameMomentAs(dateKey);
      }).toList();
      
      ref.read(moodEntriesProvider.notifier).state = [entry, ...filteredEntries];
    } catch (e) {
      throw Exception('Failed to save mood entry');
    }
  }

  Future<void> loadSymptomLogs() async {
    try {
      final logs = await StorageService.getSymptomLogs();
      ref.read(symptomLogsProvider.notifier).state = logs;
    } catch (e) {
      ref.read(symptomLogsProvider.notifier).state = [];
    }
  }

  Future<void> addSymptomLog(SymptomLog log) async {
    try {
      await StorageService.saveSymptomLog(log);
      
      // Remove any existing log for the same day and add new one
      final currentLogs = ref.read(symptomLogsProvider);
      final dateKey = DateTime(log.date.year, log.date.month, log.date.day);
      
      final filteredLogs = currentLogs.where((existing) {
        final existingDateKey = DateTime(existing.date.year, existing.date.month, existing.date.day);
        return !existingDateKey.isAtSameMomentAs(dateKey);
      }).toList();
      
      ref.read(symptomLogsProvider.notifier).state = [log, ...filteredLogs];
    } catch (e) {
      throw Exception('Failed to save symptom log');
    }
  }
}