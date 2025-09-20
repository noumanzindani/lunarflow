import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// Simple cycle data provider using StateProvider
final cycleDataProvider = StateProvider<List<CycleData>>((ref) => []);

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

// Helper providers for cycle operations
final cycleOperationsProvider = Provider((ref) => CycleOperations(ref));

class CycleOperations {
  final Ref ref;
  
  CycleOperations(this.ref);
  
  Future<void> loadCycleData() async {
    try {
      final cycleData = await StorageService.getAllCycleData();
      ref.read(cycleDataProvider.notifier).state = cycleData;
    } catch (e) {
      // Handle error
      ref.read(cycleDataProvider.notifier).state = [];
    }
  }

  Future<void> addCycleEntry(CycleData cycleData) async {
    try {
      await StorageService.saveCycleData(cycleData);
      final currentList = ref.read(cycleDataProvider);
      ref.read(cycleDataProvider.notifier).state = [cycleData, ...currentList];
    } catch (e) {
      throw Exception('Failed to save cycle data');
    }
  }

  Future<void> updateCycleEntry(CycleData updatedCycleData) async {
    try {
      await StorageService.saveCycleData(updatedCycleData);
      final currentList = ref.read(cycleDataProvider);
      ref.read(cycleDataProvider.notifier).state = currentList.map((cycle) {
        return cycle.id == updatedCycleData.id ? updatedCycleData : cycle;
      }).toList();
    } catch (e) {
      throw Exception('Failed to update cycle data');
    }
  }

  List<CycleData> getCyclesInRange(DateTime startDate, DateTime endDate) {
    final cycles = ref.read(cycleDataProvider);
    return cycles.where((cycle) {
      return cycle.periodStart.isAfter(startDate.subtract(const Duration(days: 1))) &&
             cycle.periodStart.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  double get averageCycleLength {
    final cycles = ref.read(cycleDataProvider);
    if (cycles.length < 2) return 28.0;
    
    final sortedCycles = [...cycles]..sort((a, b) => a.periodStart.compareTo(b.periodStart));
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
}