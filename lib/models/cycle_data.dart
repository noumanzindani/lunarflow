class CycleData {
  final String id;
  final DateTime periodStart;
  final DateTime? periodEnd;
  final int cycleLength;
  final FlowIntensity flowIntensity;
  final List<String> symptoms;
  final String? notes;
  final DateTime createdAt;

  const CycleData({
    required this.id,
    required this.periodStart,
    this.periodEnd,
    this.cycleLength = 28,
    this.flowIntensity = FlowIntensity.medium,
    this.symptoms = const [],
    this.notes,
    required this.createdAt,
  });

  CycleData copyWith({
    String? id,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? cycleLength,
    FlowIntensity? flowIntensity,
    List<String>? symptoms,
    String? notes,
    DateTime? createdAt,
  }) {
    return CycleData(
      id: id ?? this.id,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      cycleLength: cycleLength ?? this.cycleLength,
      flowIntensity: flowIntensity ?? this.flowIntensity,
      symptoms: symptoms ?? this.symptoms,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd?.toIso8601String(),
      'cycleLength': cycleLength,
      'flowIntensity': flowIntensity.name,
      'symptoms': symptoms,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static CycleData fromJson(Map<String, dynamic> json) {
    return CycleData(
      id: json['id'],
      periodStart: DateTime.parse(json['periodStart']),
      periodEnd: json['periodEnd'] != null ? DateTime.parse(json['periodEnd']) : null,
      cycleLength: json['cycleLength'] ?? 28,
      flowIntensity: FlowIntensity.values.firstWhere(
        (e) => e.name == json['flowIntensity'],
        orElse: () => FlowIntensity.medium,
      ),
      symptoms: List<String>.from(json['symptoms'] ?? []),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  // Calculate next period date
  DateTime get nextPeriodDate => periodStart.add(Duration(days: cycleLength));
  
  // Calculate ovulation date (typically 14 days before next period)
  DateTime get ovulationDate => nextPeriodDate.subtract(const Duration(days: 14));
  
  // Calculate fertile window (5 days before and 1 day after ovulation)
  DateTime get fertileWindowStart => ovulationDate.subtract(const Duration(days: 5));
  DateTime get fertileWindowEnd => ovulationDate.add(const Duration(days: 1));
  
  // Get current cycle phase
  CyclePhase getCurrentPhase() {
    final now = DateTime.now();
    final daysSincePeriodStart = now.difference(periodStart).inDays;
    
    if (daysSincePeriodStart < 0) return CyclePhase.menstrual;
    if (daysSincePeriodStart <= 5) return CyclePhase.menstrual;
    if (daysSincePeriodStart <= 13) return CyclePhase.follicular;
    if (daysSincePeriodStart <= 16) return CyclePhase.ovulation;
    return CyclePhase.luteal;
  }
}

enum FlowIntensity {
  light('Light'),
  medium('Medium'),
  heavy('Heavy');

  const FlowIntensity(this.displayName);
  final String displayName;
}

enum CyclePhase {
  menstrual('Menstrual'),
  follicular('Follicular'), 
  ovulation('Ovulation'),
  luteal('Luteal');

  const CyclePhase(this.displayName);
  final String displayName;
}

class PredictionData {
  final DateTime nextPeriodDate;
  final DateTime ovulationDate;
  final DateTime fertileWindowStart;
  final DateTime fertileWindowEnd;
  final CyclePhase currentPhase;
  final int daysUntilNextPeriod;

  const PredictionData({
    required this.nextPeriodDate,
    required this.ovulationDate,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.currentPhase,
    required this.daysUntilNextPeriod,
  });
}