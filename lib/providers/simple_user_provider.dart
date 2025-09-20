import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lunaflow/models/user_data.dart';
import 'package:lunaflow/services/storage_service.dart';

// User profile provider
final userProfileProvider = StateProvider<UserProfile?>((ref) => null);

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

// Helper providers for user operations
final userOperationsProvider = Provider((ref) => UserOperations(ref));

class UserOperations {
  final Ref ref;
  
  UserOperations(this.ref);
  
  void loadUserProfile() {
    try {
      final profile = StorageService.getUserProfile();
      ref.read(userProfileProvider.notifier).state = profile;
    } catch (e) {
      ref.read(userProfileProvider.notifier).state = null;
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
      ref.read(userProfileProvider.notifier).state = profile;
    } catch (e) {
      throw Exception('Failed to create user profile');
    }
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    try {
      await StorageService.saveUserProfile(updatedProfile);
      ref.read(userProfileProvider.notifier).state = updatedProfile;
    } catch (e) {
      throw Exception('Failed to update user profile');
    }
  }

  Future<void> updateName(String name) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(name: name);
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateBasicInfo({
    double? height,
    double? weight,
    DateTime? birthDate,
  }) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(
        height: height ?? currentProfile.height,
        weight: weight ?? currentProfile.weight,
        birthDate: birthDate ?? currentProfile.birthDate,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateCycleSettings({
    int? averageCycleLength,
    int? averagePeriodLength,
    DateTime? lastPeriodDate,
  }) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(
        averageCycleLength: averageCycleLength ?? currentProfile.averageCycleLength,
        averagePeriodLength: averagePeriodLength ?? currentProfile.averagePeriodLength,
        lastPeriodDate: lastPeriodDate ?? currentProfile.lastPeriodDate,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateNotificationSettings({
    bool? notificationsEnabled,
    TimeOfDay? reminderTime,
  }) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(
        notificationsEnabled: notificationsEnabled ?? currentProfile.notificationsEnabled,
        reminderTime: reminderTime ?? currentProfile.reminderTime,
      );
      await updateProfile(updatedProfile);
    }
  }

  Future<void> updateHealthGoals(List<String> healthGoals) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(healthGoals: healthGoals);
      await updateProfile(updatedProfile);
    }
  }

  Future<void> addHealthGoal(String goal) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null && !currentProfile.healthGoals.contains(goal)) {
      final updatedGoals = [...currentProfile.healthGoals, goal];
      await updateHealthGoals(updatedGoals);
    }
  }

  Future<void> removeHealthGoal(String goal) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedGoals = currentProfile.healthGoals.where((g) => g != goal).toList();
      await updateHealthGoals(updatedGoals);
    }
  }

  Future<void> recordWeight(double newWeight) async {
    final currentProfile = ref.read(userProfileProvider);
    if (currentProfile != null) {
      final updatedProfile = currentProfile.copyWith(weight: newWeight);
      await updateProfile(updatedProfile);
    }
  }

  bool get hasBasicInfo {
    final profile = ref.read(userProfileProvider);
    return profile?.name != null && 
           profile?.birthDate != null && 
           profile?.height != null && 
           profile?.weight != null;
  }

  bool get hasCycleInfo {
    final profile = ref.read(userProfileProvider);
    return profile?.lastPeriodDate != null;
  }

  double get profileCompleteness {
    final profile = ref.read(userProfileProvider);
    if (profile == null) return 0.0;
    
    int completedSections = 0;
    int totalSections = 4;

    // Basic info
    if (hasBasicInfo) completedSections++;
    
    // Cycle info
    if (hasCycleInfo) completedSections++;
    
    // Health goals
    if (profile.healthGoals.isNotEmpty) completedSections++;
    
    // Notification settings
    if (profile.reminderTime != null) completedSections++;

    return completedSections / totalSections;
  }

  Future<void> clearProfile() async {
    try {
      await StorageService.clearAllData();
      ref.read(userProfileProvider.notifier).state = null;
    } catch (e) {
      throw Exception('Failed to clear profile');
    }
  }
}