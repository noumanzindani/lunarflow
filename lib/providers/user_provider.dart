import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lunaflow/models/user_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// User profile provider
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
  return UserProfileNotifier();
});

// User onboarding status provider
final isOnboardingCompleteProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile?.isProfileComplete ?? false;
});

// User BMI category provider
final userBMIProvider = Provider<String>((ref) {
  final profile = ref.watch(userProfileProvider);
  return profile?.bmiCategory ?? 'Unknown';
});

class UserProfileNotifier extends StateNotifier<UserProfile?> {
  UserProfileNotifier() : super(null) {
    _loadUserProfile();
  }

  void _loadUserProfile() {
    try {
      final profile = StorageService.getUserProfile();
      state = profile;
    } catch (e) {
      state = null;
    }
  }

  Future<void> createProfile({
    required String name,
    required DateTime birthDate,
    required double height,
    required double weight,
    DateTime? lastPeriodDate,
    int averageCycleLength = 28,
    int averagePeriodLength = 5,
    List<String> healthGoals = const [],
  }) async {
    try {
      final profile = UserProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        birthDate: birthDate,
        height: height,
        weight: weight,
        lastPeriodDate: lastPeriodDate,
        averageCycleLength: averageCycleLength,
        averagePeriodLength: averagePeriodLength,
        healthGoals: healthGoals,
        createdAt: DateTime.now(),
      );

      await StorageService.saveUserProfile(profile);
      state = profile;
    } catch (e) {
      throw Exception('Failed to create user profile');
    }
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    try {
      await StorageService.saveUserProfile(updatedProfile);
      state = updatedProfile;
    } catch (e) {
      throw Exception('Failed to update user profile');
    }
  }

  Future<void> updateName(String name) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(name: name);
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateBasicInfo({
    double? height,
    double? weight,
    DateTime? birthDate,
  }) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(
        height: height ?? state!.height,
        weight: weight ?? state!.weight,
        birthDate: birthDate ?? state!.birthDate,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateCycleSettings({
    int? averageCycleLength,
    int? averagePeriodLength,
    DateTime? lastPeriodDate,
  }) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(
        averageCycleLength: averageCycleLength ?? state!.averageCycleLength,
        averagePeriodLength: averagePeriodLength ?? state!.averagePeriodLength,
        lastPeriodDate: lastPeriodDate ?? state!.lastPeriodDate,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateNotificationSettings({
    bool? notificationsEnabled,
    TimeOfDay? reminderTime,
  }) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(
        notificationsEnabled: notificationsEnabled ?? state!.notificationsEnabled,
        reminderTime: reminderTime ?? state!.reminderTime,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateHealthGoals(List<String> healthGoals) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(healthGoals: healthGoals);
      await updateProfile(updatedProfile);
    }
  }

  Future<void> addHealthGoal(String goal) async {
    if (state != null && !state!.healthGoals.contains(goal)) {
      final updatedGoals = [...state!.healthGoals, goal];
      await updateHealthGoals(updatedGoals);
    }
  }

  Future<void> removeHealthGoal(String goal) async {
    if (state != null) {
      final updatedGoals = state!.healthGoals.where((g) => g != goal).toList();
      await updateHealthGoals(updatedGoals);
    }
  }

  // Calculate and update weight based on new entry
  Future<void> recordWeight(double newWeight) async {
    if (state != null) {
      final updatedProfile = state!.copyWith(weight: newWeight);
      await updateProfile(updatedProfile);
    }
  }

  // Helper methods for profile completeness
  bool get hasBasicInfo => state?.name != null && 
                          state?.birthDate != null && 
                          state?.height != null && 
                          state?.weight != null;

  bool get hasCycleInfo => state?.lastPeriodDate != null;

  double get profileCompleteness {
    if (state == null) return 0.0;
    
    int completedSections = 0;
    int totalSections = 4;

    // Basic info
    if (hasBasicInfo) completedSections++;
    
    // Cycle info
    if (hasCycleInfo) completedSections++;
    
    // Health goals
    if (state!.healthGoals.isNotEmpty) completedSections++;
    
    // Notification settings
    if (state!.reminderTime != null) completedSections++;

    return completedSections / totalSections;
  }

  void refresh() {
    _loadUserProfile();
  }

  Future<void> clearProfile() async {
    try {
      await StorageService.clearAllData();
      state = null;
    } catch (e) {
      throw Exception('Failed to clear profile');
    }
  }
}