import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// Cycle data state provider
final cycleDataProvider = StateNotifierProvider<CycleDataNotifier, List<CycleData>>((ref) {
  return CycleDataNotifier();
});

// Latest cycle data provider
final latestCycleProvider = FutureProvider<CycleData?>((ref) async {
  return await StorageService.getLatestCycleData();
});

// Current predictions provider
final currentPredictionProvider = Provider<PredictionData?>((ref) {
  final cycleDataList = ref.watch(cycleDataProvider);
  if (cycleDataList.isEmpty) return null;
  
  final latestCycle = cycleDataList.first;
  final now = DateTime.now();
  final daysUntilNextPeriod = latestCycle.nextPeriodDate.difference(now).inDays;
  
  return PredictionData(
    nextPeriodDate: latestCycle.nextPeriodDate,
    ovulationDate: latestCycle.ovulationDate,
    fertileWindowStart: latestCycle.fertileWindowStart,
    fertileWindowEnd: latestCycle.fertileWindowEnd,
    currentPhase: latestCycle.getCurrentPhase(),
    daysUntilNextPeriod: daysUntilNextPeriod > 0 ? daysUntilNextPeriod : 0,
  );
});

// Cycle phase color provider
final cyclePhaseColorProvider = Provider<Map<CyclePhase, int>>((ref) {
  return {
    CyclePhase.menstrual: 0xFFFFB6C1, // Light Pink
    CyclePhase.follicular: 0xFFE6E6FA, // Lavender
    CyclePhase.ovulation: 0xFFB0E0E6, // Powder Blue
    CyclePhase.luteal: 0xFFF0F8FF, // Alice Blue
  };
});

class CycleDataNotifier extends StateNotifier<List<CycleData>> {
  CycleDataNotifier() : super([]) {
    _loadCycleData();
  }

  Future<void> _loadCycleData() async {
    try {
      final cycleData = await StorageService.getAllCycleData();
      state = cycleData;
    } catch (e) {
      // Handle error - could log or show user feedback
      state = [];
    }
  }

  Future<void> addCycleEntry(CycleData cycleData) async {
    try {
      await StorageService.saveCycleData(cycleData);
      state = [cycleData, ...state];
    } catch (e) {
      // Handle error
      throw Exception('Failed to save cycle data');
    }
  }

  Future<void> updateCycleEntry(CycleData updatedCycleData) async {
    try {
      await StorageService.saveCycleData(updatedCycleData);
      state = state.map((cycle) {
        return cycle.id == updatedCycleData.id ? updatedCycleData : cycle;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update cycle data');
    }
  }

  Future<void> deleteCycleEntry(String id) async {
    // Note: Add delete method to StorageService if needed
    state = state.where((cycle) => cycle.id != id).toList();
  }

  // Get cycles within a date range
  List<CycleData> getCyclesInRange(DateTime startDate, DateTime endDate) {
    return state.where((cycle) {
      return cycle.periodStart.isAfter(startDate.subtract(const Duration(days: 1))) &&
             cycle.periodStart.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  // Calculate average cycle length
  double get averageCycleLength {
    if (state.length < 2) return 28.0;
    
    final sortedCycles = [...state]..sort((a, b) => a.periodStart.compareTo(b.periodStart));
    double totalLength = 0;
    int count = 0;
    
    for (int i = 1; i < sortedCycles.length; i++) {
      final daysBetween = sortedCycles[i].periodStart.difference(sortedCycles[i-1].periodStart).inDays;
      if (daysBetween > 0 && daysBetween < 50) { // Reasonable cycle length
        totalLength += daysBetween;
        count++;
      }
    }
    
    return count > 0 ? totalLength / count : 28.0;
  }

  // Get cycle trends
  Map<String, dynamic> getCycleTrends() {
    if (state.length < 3) {
      return {
        'averageLength': averageCycleLength,
        'regularityScore': 1.0,
        'trendDirection': 'stable',
      };
    }

    final recentCycles = state.take(6).toList();
    final lengths = <double>[];
    
    for (int i = 1; i < recentCycles.length; i++) {
      final daysBetween = recentCycles[i-1].periodStart.difference(recentCycles[i].periodStart).inDays.abs();
      if (daysBetween > 0 && daysBetween < 50) {
        lengths.add(daysBetween.toDouble());
      }
    }

    if (lengths.isEmpty) {
      return {
        'averageLength': 28.0,
        'regularityScore': 1.0,
        'trendDirection': 'stable',
      };
    }

    final average = lengths.reduce((a, b) => a + b) / lengths.length;
    final variance = lengths.map((length) => (length - average) * (length - average)).reduce((a, b) => a + b) / lengths.length;
    final regularityScore = 1.0 - (variance / 100).clamp(0.0, 1.0);

    String trendDirection = 'stable';
    if (lengths.length >= 3) {
      final recent = lengths.take(3).toList();
      final older = lengths.skip(3).take(3).toList();
      if (older.isNotEmpty) {
        final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
        final olderAvg = older.reduce((a, b) => a + b) / older.length;
        if (recentAvg > olderAvg + 1) {
          trendDirection = 'lengthening';
        } else if (recentAvg < olderAvg - 1) {
          trendDirection = 'shortening';
        }
      }
    }

    return {
      'averageLength': average,
      'regularityScore': regularityScore,
      'trendDirection': trendDirection,
      'variance': variance,
    };
  }

  void refresh() {
    _loadCycleData();
  }
}