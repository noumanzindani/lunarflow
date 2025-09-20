class MoodEntry {
  final String id;
  final DateTime date;
  final MoodType mood;
  final int energyLevel; // 1-10 scale
  final List<String> symptoms;
  final String? notes;

  const MoodEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.energyLevel,
    this.symptoms = const [],
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood.name,
      'energyLevel': energyLevel,
      'symptoms': symptoms,
      'notes': notes,
    };
  }

  static MoodEntry fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'],
      date: DateTime.parse(json['date']),
      mood: MoodType.values.firstWhere((e) => e.name == json['mood']),
      energyLevel: json['energyLevel'],
      symptoms: List<String>.from(json['symptoms'] ?? []),
      notes: json['notes'],
    );
  }

  MoodEntry copyWith({
    String? id,
    DateTime? date,
    MoodType? mood,
    int? energyLevel,
    List<String>? symptoms,
    String? notes,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      energyLevel: energyLevel ?? this.energyLevel,
      symptoms: symptoms ?? this.symptoms,
      notes: notes ?? this.notes,
    );
  }
}

enum MoodType {
  happy('😊', 'Happy', 'Feeling great and positive'),
  excited('🤩', 'Excited', 'Full of energy and enthusiasm'),
  calm('😌', 'Calm', 'Peaceful and relaxed'),
  neutral('😐', 'Neutral', 'Balanced and steady'),
  tired('😴', 'Tired', 'Low energy and sleepy'),
  stressed('😰', 'Stressed', 'Feeling overwhelmed'),
  sad('😢', 'Sad', 'Down and melancholic'),
  angry('😠', 'Angry', 'Frustrated and irritated'),
  anxious('😟', 'Anxious', 'Worried and nervous'),
  confident('😎', 'Confident', 'Strong and self-assured');

  const MoodType(this.emoji, this.displayName, this.description);
  final String emoji;
  final String displayName;
  final String description;
}

class WellnessTip {
  final String id;
  final String title;
  final String description;
  final WellnessTipType type;
  final List<String> benefits;
  final String? imageUrl;
  final int durationMinutes;

  const WellnessTip({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.benefits = const [],
    this.imageUrl,
    this.durationMinutes = 5,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'benefits': benefits,
      'imageUrl': imageUrl,
      'durationMinutes': durationMinutes,
    };
  }

  static WellnessTip fromJson(Map<String, dynamic> json) {
    return WellnessTip(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: WellnessTipType.values.firstWhere((e) => e.name == json['type']),
      benefits: List<String>.from(json['benefits'] ?? []),
      imageUrl: json['imageUrl'],
      durationMinutes: json['durationMinutes'] ?? 5,
    );
  }
}

enum WellnessTipType {
  breathing('Breathing Exercise'),
  meditation('Meditation'),
  stretching('Stretching'),
  nutrition('Nutrition'),
  selfcare('Self Care'),
  sleep('Sleep');

  const WellnessTipType(this.displayName);
  final String displayName;
}

class SymptomLog {
  final String id;
  final DateTime date;
  final List<String> physicalSymptoms;
  final List<String> emotionalSymptoms;
  final int painLevel; // 1-10 scale
  final String? notes;

  const SymptomLog({
    required this.id,
    required this.date,
    this.physicalSymptoms = const [],
    this.emotionalSymptoms = const [],
    this.painLevel = 0,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'physicalSymptoms': physicalSymptoms,
      'emotionalSymptoms': emotionalSymptoms,
      'painLevel': painLevel,
      'notes': notes,
    };
  }

  static SymptomLog fromJson(Map<String, dynamic> json) {
    return SymptomLog(
      id: json['id'],
      date: DateTime.parse(json['date']),
      physicalSymptoms: List<String>.from(json['physicalSymptoms'] ?? []),
      emotionalSymptoms: List<String>.from(json['emotionalSymptoms'] ?? []),
      painLevel: json['painLevel'] ?? 0,
      notes: json['notes'],
    );
  }

  SymptomLog copyWith({
    String? id,
    DateTime? date,
    List<String>? physicalSymptoms,
    List<String>? emotionalSymptoms,
    int? painLevel,
    String? notes,
  }) {
    return SymptomLog(
      id: id ?? this.id,
      date: date ?? this.date,
      physicalSymptoms: physicalSymptoms ?? this.physicalSymptoms,
      emotionalSymptoms: emotionalSymptoms ?? this.emotionalSymptoms,
      painLevel: painLevel ?? this.painLevel,
      notes: notes ?? this.notes,
    );
  }
}

// Common symptoms lists
class CommonSymptoms {
  static const List<String> physical = [
    'Cramps',
    'Headache',
    'Bloating',
    'Breast tenderness',
    'Back pain',
    'Nausea',
    'Fatigue',
    'Hot flashes',
    'Dizziness',
    'Joint pain',
  ];

  static const List<String> emotional = [
    'Mood swings',
    'Irritability',
    'Depression',
    'Anxiety',
    'Emotional sensitivity',
    'Food cravings',
    'Sleep issues',
    'Brain fog',
    'Low motivation',
    'Social withdrawal',
  ];
}