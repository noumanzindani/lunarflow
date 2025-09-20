class UserProfile {
  final String id;
  final String? name;
  final DateTime? birthDate;
  final double? height; // in cm
  final double? weight; // in kg
  final int averageCycleLength;
  final int averagePeriodLength;
  final bool notificationsEnabled;
  final TimeOfDay? reminderTime;
  final List<String> healthGoals;
  final DateTime createdAt;
  final DateTime? lastPeriodDate;

  const UserProfile({
    required this.id,
    this.name,
    this.birthDate,
    this.height,
    this.weight,
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.notificationsEnabled = true,
    this.reminderTime,
    this.healthGoals = const [],
    required this.createdAt,
    this.lastPeriodDate,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    double? height,
    double? weight,
    int? averageCycleLength,
    int? averagePeriodLength,
    bool? notificationsEnabled,
    TimeOfDay? reminderTime,
    List<String>? healthGoals,
    DateTime? createdAt,
    DateTime? lastPeriodDate,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      healthGoals: healthGoals ?? this.healthGoals,
      createdAt: createdAt ?? this.createdAt,
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birthDate': birthDate?.toIso8601String(),
      'height': height,
      'weight': weight,
      'averageCycleLength': averageCycleLength,
      'averagePeriodLength': averagePeriodLength,
      'notificationsEnabled': notificationsEnabled,
      'reminderTime': reminderTime != null 
          ? '${reminderTime!.hour}:${reminderTime!.minute}' 
          : null,
      'healthGoals': healthGoals,
      'createdAt': createdAt.toIso8601String(),
      'lastPeriodDate': lastPeriodDate?.toIso8601String(),
    };
  }

  static UserProfile fromJson(Map<String, dynamic> json) {
    TimeOfDay? reminderTime;
    if (json['reminderTime'] != null) {
      final timeParts = json['reminderTime'].split(':');
      reminderTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
    }

    return UserProfile(
      id: json['id'],
      name: json['name'],
      birthDate: json['birthDate'] != null 
          ? DateTime.parse(json['birthDate']) 
          : null,
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      averageCycleLength: json['averageCycleLength'] ?? 28,
      averagePeriodLength: json['averagePeriodLength'] ?? 5,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      reminderTime: reminderTime,
      healthGoals: List<String>.from(json['healthGoals'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      lastPeriodDate: json['lastPeriodDate'] != null 
          ? DateTime.parse(json['lastPeriodDate']) 
          : null,
    );
  }

  // Calculate age if birthDate is available
  int? get age {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month || 
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  // Calculate BMI if height and weight are available
  double? get bmi {
    if (height == null || weight == null) return null;
    final heightInM = height! / 100;
    return weight! / (heightInM * heightInM);
  }

  // Get BMI category
  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return 'Unknown';
    
    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25) return 'Normal weight';
    if (bmiValue < 30) return 'Overweight';
    return 'Obese';
  }

  // Check if profile is complete
  bool get isProfileComplete {
    return name != null && 
           birthDate != null && 
           height != null && 
           weight != null &&
           lastPeriodDate != null;
  }
}

class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  @override
  String toString() {
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr';
  }

  String format12Hour() {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$displayHour:$minuteStr $period';
  }
}

// Health goals options
class HealthGoals {
  static const List<String> options = [
    'Track menstrual cycle',
    'Improve fitness',
    'Reduce PMS symptoms',
    'Better sleep quality',
    'Stress management',
    'Weight management',
    'Increase energy',
    'Better nutrition',
    'Regular exercise',
    'Mental wellness',
  ];
}