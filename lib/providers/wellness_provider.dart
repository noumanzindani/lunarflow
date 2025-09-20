import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lunaflow/models/wellness_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// Mood entries provider
final moodEntriesProvider = StateNotifierProvider<MoodEntriesNotifier, List<MoodEntry>>((ref) {
  return MoodEntriesNotifier();
});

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
final symptomLogsProvider = StateNotifierProvider<SymptomLogsNotifier, List<SymptomLog>>((ref) {
  return SymptomLogsNotifier();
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
  
  // Calculate average energy level
  final avgEnergy = recentEntries.map((e) => e.energyLevel).reduce((a, b) => a + b) / recentEntries.length;
  
  // Find most common mood
  final moodCounts = <MoodType, int>{};
  for (final entry in recentEntries) {
    moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
  }
  final mostCommonMood = moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  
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

class MoodEntriesNotifier extends StateNotifier<List<MoodEntry>> {
  MoodEntriesNotifier() : super([]) {
    _loadMoodEntries();
  }

  Future<void> _loadMoodEntries() async {
    try {
      final entries = await StorageService.getMoodEntries();
      state = entries;
    } catch (e) {
      state = [];
    }
  }

  Future<void> addMoodEntry(MoodEntry entry) async {
    try {
      await StorageService.saveMoodEntry(entry);
      
      // Remove any existing entry for the same day and add new one
      final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
      state = [
        entry,
        ...state.where((existing) {
          final existingDateKey = DateTime(existing.date.year, existing.date.month, existing.date.day);
          return !existingDateKey.isAtSameMomentAs(dateKey);
        })
      ];
    } catch (e) {
      throw Exception('Failed to save mood entry');
    }
  }

  Future<void> updateMoodEntry(MoodEntry updatedEntry) async {
    try {
      await StorageService.saveMoodEntry(updatedEntry);
      state = state.map((entry) {
        return entry.id == updatedEntry.id ? updatedEntry : entry;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update mood entry');
    }
  }

  // Get mood entries for a specific date range
  List<MoodEntry> getEntriesInRange(DateTime startDate, DateTime endDate) {
    return state.where((entry) {
      return entry.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             entry.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  // Get mood pattern by weekday
  Map<int, List<MoodEntry>> getMoodByWeekday() {
    final groupedByWeekday = <int, List<MoodEntry>>{};
    
    for (final entry in state) {
      final weekday = entry.date.weekday;
      groupedByWeekday[weekday] = [...(groupedByWeekday[weekday] ?? []), entry];
    }
    
    return groupedByWeekday;
  }

  void refresh() {
    _loadMoodEntries();
  }
}

class SymptomLogsNotifier extends StateNotifier<List<SymptomLog>> {
  SymptomLogsNotifier() : super([]) {
    _loadSymptomLogs();
  }

  Future<void> _loadSymptomLogs() async {
    try {
      final logs = await StorageService.getSymptomLogs();
      state = logs;
    } catch (e) {
      state = [];
    }
  }

  Future<void> addSymptomLog(SymptomLog log) async {
    try {
      await StorageService.saveSymptomLog(log);
      
      // Remove any existing log for the same day and add new one
      final dateKey = DateTime(log.date.year, log.date.month, log.date.day);
      state = [
        log,
        ...state.where((existing) {
          final existingDateKey = DateTime(existing.date.year, existing.date.month, existing.date.day);
          return !existingDateKey.isAtSameMomentAs(dateKey);
        })
      ];
    } catch (e) {
      throw Exception('Failed to save symptom log');
    }
  }

  Future<void> updateSymptomLog(SymptomLog updatedLog) async {
    try {
      await StorageService.saveSymptomLog(updatedLog);
      state = state.map((log) {
        return log.id == updatedLog.id ? updatedLog : log;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update symptom log');
    }
  }

  // Get most common symptoms
  Map<String, int> getMostCommonSymptoms() {
    final symptomCounts = <String, int>{};
    
    for (final log in state) {
      for (final symptom in [...log.physicalSymptoms, ...log.emotionalSymptoms]) {
        symptomCounts[symptom] = (symptomCounts[symptom] ?? 0) + 1;
      }
    }
    
    final sortedSymptoms = symptomCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Map.fromEntries(sortedSymptoms.take(10));
  }

  void refresh() {
    _loadSymptomLogs();
  }
}