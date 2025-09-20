import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:lunaflow/models/cycle_data.dart';
import 'package:lunaflow/models/fitness_data.dart';
import 'package:lunaflow/models/wellness_data.dart';
import 'package:lunaflow/models/user_data.dart';

class StorageService {
  static Database? _database;
  static SharedPreferences? _prefs;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _database = await _initDatabase();
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'flow_fit.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Create tables
        await db.execute('''
          CREATE TABLE cycle_data (
            id TEXT PRIMARY KEY,
            period_start TEXT NOT NULL,
            period_end TEXT,
            cycle_length INTEGER DEFAULT 28,
            flow_intensity TEXT DEFAULT 'medium',
            symptoms TEXT,
            notes TEXT,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE health_metrics (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            weight REAL,
            body_fat REAL,
            sleep_hours INTEGER,
            water_intake INTEGER,
            steps INTEGER,
            notes TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE mood_entries (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            mood TEXT NOT NULL,
            energy_level INTEGER NOT NULL,
            symptoms TEXT,
            notes TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE symptom_logs (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            physical_symptoms TEXT,
            emotional_symptoms TEXT,
            pain_level INTEGER DEFAULT 0,
            notes TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE workouts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            calories_burned INTEGER DEFAULT 0,
            date TEXT NOT NULL,
            recommended_for TEXT NOT NULL,
            description TEXT NOT NULL,
            benefits TEXT
          )
        ''');
      },
    );
  }

  // User Profile methods
  static Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs!.setString('user_profile', jsonEncode(profile.toJson()));
  }

  static UserProfile? getUserProfile() {
    final profileJson = _prefs!.getString('user_profile');
    if (profileJson != null) {
      return UserProfile.fromJson(jsonDecode(profileJson));
    }
    return null;
  }

  // Cycle Data methods
  static Future<void> saveCycleData(CycleData cycleData) async {
    final db = _database!;
    await db.insert(
      'cycle_data',
      {
        'id': cycleData.id,
        'period_start': cycleData.periodStart.toIso8601String(),
        'period_end': cycleData.periodEnd?.toIso8601String(),
        'cycle_length': cycleData.cycleLength,
        'flow_intensity': cycleData.flowIntensity.name,
        'symptoms': jsonEncode(cycleData.symptoms),
        'notes': cycleData.notes,
        'created_at': cycleData.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<CycleData>> getAllCycleData() async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'cycle_data',
      orderBy: 'period_start DESC',
    );

    return maps.map((map) => CycleData.fromJson({
      'id': map['id'],
      'periodStart': map['period_start'],
      'periodEnd': map['period_end'],
      'cycleLength': map['cycle_length'],
      'flowIntensity': map['flow_intensity'],
      'symptoms': jsonDecode(map['symptoms'] ?? '[]'),
      'notes': map['notes'],
      'createdAt': map['created_at'],
    })).toList();
  }

  static Future<CycleData?> getLatestCycleData() async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'cycle_data',
      orderBy: 'period_start DESC',
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return CycleData.fromJson({
        'id': maps.first['id'],
        'periodStart': maps.first['period_start'],
        'periodEnd': maps.first['period_end'],
        'cycleLength': maps.first['cycle_length'],
        'flowIntensity': maps.first['flow_intensity'],
        'symptoms': jsonDecode(maps.first['symptoms'] ?? '[]'),
        'notes': maps.first['notes'],
        'createdAt': maps.first['created_at'],
      });
    }
    return null;
  }

  // Health Metrics methods
  static Future<void> saveHealthMetrics(HealthMetrics metrics) async {
    final db = _database!;
    await db.insert(
      'health_metrics',
      {
        'id': metrics.id,
        'date': metrics.date.toIso8601String(),
        'weight': metrics.weight,
        'body_fat': metrics.bodyFat,
        'sleep_hours': metrics.sleepHours,
        'water_intake': metrics.waterIntake,
        'steps': metrics.steps,
        'notes': metrics.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<HealthMetrics>> getHealthMetrics({int? limit}) async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'health_metrics',
      orderBy: 'date DESC',
      limit: limit,
    );

    return maps.map((map) => HealthMetrics.fromJson({
      'id': map['id'],
      'date': map['date'],
      'weight': map['weight'],
      'bodyFat': map['body_fat'],
      'sleepHours': map['sleep_hours'],
      'waterIntake': map['water_intake'],
      'steps': map['steps'],
      'notes': map['notes'],
    })).toList();
  }

  // Mood Entry methods
  static Future<void> saveMoodEntry(MoodEntry entry) async {
    final db = _database!;
    await db.insert(
      'mood_entries',
      {
        'id': entry.id,
        'date': entry.date.toIso8601String(),
        'mood': entry.mood.name,
        'energy_level': entry.energyLevel,
        'symptoms': jsonEncode(entry.symptoms),
        'notes': entry.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<MoodEntry>> getMoodEntries({int? limit}) async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'mood_entries',
      orderBy: 'date DESC',
      limit: limit,
    );

    return maps.map((map) => MoodEntry.fromJson({
      'id': map['id'],
      'date': map['date'],
      'mood': map['mood'],
      'energyLevel': map['energy_level'],
      'symptoms': jsonDecode(map['symptoms'] ?? '[]'),
      'notes': map['notes'],
    })).toList();
  }

  static Future<MoodEntry?> getTodaysMoodEntry() async {
    final db = _database!;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'mood_entries',
      where: 'date >= ? AND date < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return MoodEntry.fromJson({
        'id': maps.first['id'],
        'date': maps.first['date'],
        'mood': maps.first['mood'],
        'energyLevel': maps.first['energy_level'],
        'symptoms': jsonDecode(maps.first['symptoms'] ?? '[]'),
        'notes': maps.first['notes'],
      });
    }
    return null;
  }

  // Workout methods
  static Future<void> saveWorkout(WorkoutData workout) async {
    final db = _database!;
    await db.insert(
      'workouts',
      {
        'id': workout.id,
        'name': workout.name,
        'type': workout.type.name,
        'duration_minutes': workout.durationMinutes,
        'calories_burned': workout.caloriesBurned,
        'date': workout.date.toIso8601String(),
        'recommended_for': workout.recommendedFor.name,
        'description': workout.description,
        'benefits': jsonEncode(workout.benefits),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<WorkoutData>> getWorkouts({int? limit}) async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'workouts',
      orderBy: 'date DESC',
      limit: limit,
    );

    return maps.map((map) => WorkoutData.fromJson({
      'id': map['id'],
      'name': map['name'],
      'type': map['type'],
      'durationMinutes': map['duration_minutes'],
      'caloriesBurned': map['calories_burned'],
      'date': map['date'],
      'recommendedFor': map['recommended_for'],
      'description': map['description'],
      'benefits': jsonDecode(map['benefits'] ?? '[]'),
    })).toList();
  }

  // Symptom Log methods
  static Future<void> saveSymptomLog(SymptomLog log) async {
    final db = _database!;
    await db.insert(
      'symptom_logs',
      {
        'id': log.id,
        'date': log.date.toIso8601String(),
        'physical_symptoms': jsonEncode(log.physicalSymptoms),
        'emotional_symptoms': jsonEncode(log.emotionalSymptoms),
        'pain_level': log.painLevel,
        'notes': log.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<SymptomLog>> getSymptomLogs({int? limit}) async {
    final db = _database!;
    final List<Map<String, dynamic>> maps = await db.query(
      'symptom_logs',
      orderBy: 'date DESC',
      limit: limit,
    );

    return maps.map((map) => SymptomLog.fromJson({
      'id': map['id'],
      'date': map['date'],
      'physicalSymptoms': jsonDecode(map['physical_symptoms'] ?? '[]'),
      'emotionalSymptoms': jsonDecode(map['emotional_symptoms'] ?? '[]'),
      'painLevel': map['pain_level'],
      'notes': map['notes'],
    })).toList();
  }

  // Clear all data
  static Future<void> clearAllData() async {
    final db = _database!;
    await db.delete('cycle_data');
    await db.delete('health_metrics');
    await db.delete('mood_entries');
    await db.delete('symptom_logs');
    await db.delete('workouts');
    await _prefs!.clear();
  }
}