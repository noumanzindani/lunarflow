import 'package:lunaflow/models/cycle_data.dart';

class WorkoutData {
  final String id;
  final String name;
  final WorkoutType type;
  final int durationMinutes;
  final int caloriesBurned;
  final DateTime date;
  final CyclePhase recommendedFor;
  final String description;
  final List<String> benefits;

  const WorkoutData({
    required this.id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    this.caloriesBurned = 0,
    required this.date,
    required this.recommendedFor,
    required this.description,
    this.benefits = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'date': date.toIso8601String(),
      'recommendedFor': recommendedFor.name,
      'description': description,
      'benefits': benefits,
    };
  }

  static WorkoutData fromJson(Map<String, dynamic> json) {
    return WorkoutData(
      id: json['id'],
      name: json['name'],
      type: WorkoutType.values.firstWhere((e) => e.name == json['type']),
      durationMinutes: json['durationMinutes'],
      caloriesBurned: json['caloriesBurned'] ?? 0,
      date: DateTime.parse(json['date']),
      recommendedFor: CyclePhase.values.firstWhere((e) => e.name == json['recommendedFor']),
      description: json['description'],
      benefits: List<String>.from(json['benefits'] ?? []),
    );
  }
}

enum WorkoutType {
  yoga('Yoga', 'yoga'),
  cardio('Cardio', 'cardio'),
  strength('Strength', 'strength'),
  pilates('Pilates', 'pilates'),
  walking('Walking', 'walking'),
  swimming('Swimming', 'swimming'),
  stretching('Stretching', 'stretching');

  const WorkoutType(this.displayName, this.category);
  final String displayName;
  final String category;
}

class HealthMetrics {
  final String id;
  final DateTime date;
  final double? weight;
  final double? bodyFat;
  final int? sleepHours;
  final int? waterIntake;
  final int? steps;
  final String? notes;

  const HealthMetrics({
    required this.id,
    required this.date,
    this.weight,
    this.bodyFat,
    this.sleepHours,
    this.waterIntake,
    this.steps,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'weight': weight,
      'bodyFat': bodyFat,
      'sleepHours': sleepHours,
      'waterIntake': waterIntake,
      'steps': steps,
      'notes': notes,
    };
  }

  static HealthMetrics fromJson(Map<String, dynamic> json) {
    return HealthMetrics(
      id: json['id'],
      date: DateTime.parse(json['date']),
      weight: json['weight']?.toDouble(),
      bodyFat: json['bodyFat']?.toDouble(),
      sleepHours: json['sleepHours'],
      waterIntake: json['waterIntake'],
      steps: json['steps'],
      notes: json['notes'],
    );
  }

  HealthMetrics copyWith({
    String? id,
    DateTime? date,
    double? weight,
    double? bodyFat,
    int? sleepHours,
    int? waterIntake,
    int? steps,
    String? notes,
  }) {
    return HealthMetrics(
      id: id ?? this.id,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      bodyFat: bodyFat ?? this.bodyFat,
      sleepHours: sleepHours ?? this.sleepHours,
      waterIntake: waterIntake ?? this.waterIntake,
      steps: steps ?? this.steps,
      notes: notes ?? this.notes,
    );
  }

  // Calculate BMI if weight is available
  double? calculateBMI(double heightInCm) {
    if (weight == null) return null;
    final heightInM = heightInCm / 100;
    return weight! / (heightInM * heightInM);
  }
}