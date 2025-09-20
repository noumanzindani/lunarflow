import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

enum FlowIntensity { none, spotting, normal, heavy }

extension FlowIntensityExtension on FlowIntensity {
  String get name {
    switch (this) {
      case FlowIntensity.none:
        return 'None';
      case FlowIntensity.spotting:
        return 'Spotting';
      case FlowIntensity.normal:
        return 'Normal';
      case FlowIntensity.heavy:
        return 'Heavy';
    }
  }

  Color get color {
    switch (this) {
      case FlowIntensity.none:
        return Colors.transparent;
      case FlowIntensity.spotting:
        return const Color(0xFFFFB6C1); // Light pink
      case FlowIntensity.normal:
        return const Color(0xFFFF69B4); // Medium pink
      case FlowIntensity.heavy:
        return const Color(0xFFC71585); // Dark red-pink
    }
  }
}

class CycleDay {
  final DateTime date;
  final FlowIntensity flowIntensity;

  CycleDay({required this.date, required this.flowIntensity});

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'flow_intensity': flowIntensity.index,
    };
  }

  static CycleDay fromMap(Map<String, dynamic> map) {
    return CycleDay(
      date: DateTime.parse(map['date']),
      flowIntensity: FlowIntensity.values[map['flow_intensity']],
    );
  }
}

class CycleTrackerScreen extends StatefulWidget {
  const CycleTrackerScreen({super.key});

  @override
  State<CycleTrackerScreen> createState() => _CycleTrackerScreenState();
}

class _CycleTrackerScreenState extends State<CycleTrackerScreen> {
  Database? _database;
  final Map<DateTime, CycleDay> _cycleDays = {};
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await _initDatabase();
      await _loadSavedDays();
    } catch (e) {
      print('Error initializing app: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _initDatabase() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), 'cycle_tracker.db'),
      version: 1,
    );
    
    // Ensure the table exists
    await _database!.execute('''
      CREATE TABLE IF NOT EXISTS cycle_days(
        date TEXT PRIMARY KEY,
        flow_intensity INTEGER
      )
    ''');
  }

  Future<void> _loadSavedDays() async {
    if (_database == null) return;
    
    try {
      final List<Map<String, dynamic>> maps = await _database!.query('cycle_days');
      
      setState(() {
        for (var map in maps) {
          final cycleDay = CycleDay.fromMap(map);
          _cycleDays[DateTime(cycleDay.date.year, cycleDay.date.month, cycleDay.date.day)] = cycleDay;
        }
      });
    } catch (e) {
      print('Error loading saved days: $e');
      // If there's an error, recreate the table
      await _database!.execute('DROP TABLE IF EXISTS cycle_days');
      await _database!.execute('''
        CREATE TABLE cycle_days(
          date TEXT PRIMARY KEY,
          flow_intensity INTEGER
        )
      ''');
    }
  }

  Future<void> _saveDay(DateTime date, FlowIntensity intensity) async {
    if (_database == null) return;
    
    final cycleDay = CycleDay(date: date, flowIntensity: intensity);
    
    await _database!.insert(
      'cycle_days',
      cycleDay.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    setState(() {
      _cycleDays[DateTime(date.year, date.month, date.day)] = cycleDay;
    });
  }

  Future<void> _deleteDay(DateTime date) async {
    if (_database == null) return;
    
    await _database!.delete(
      'cycle_days',
      where: 'date = ?',
      whereArgs: [date.toIso8601String()],
    );
    
    setState(() {
      _cycleDays.remove(DateTime(date.year, date.month, date.day));
    });
  }

  void _showIntensityDialog(DateTime date,BuildContext context) {
    final existingIntensity = _cycleDays[DateTime(date.year, date.month, date.day)]?.flowIntensity;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: Text('Flow Intensity for ${DateFormat('MMM dd').format(date)}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...FlowIntensity.values.map((intensity) {
                    if (intensity == FlowIntensity.none) return const SizedBox.shrink();
                    
                    return ListTile(
                      leading: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: intensity.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(intensity.name),
                      trailing: existingIntensity == intensity
                          ? const Icon(Icons.check, color: Colors.pink)
                          : null,
                      onTap: () {
                        _saveDay(date, intensity);
                        Navigator.of(dialogContext).pop();
                      },
                    );
                  }).toList(),
                  
                  if (existingIntensity != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: OutlinedButton(
                        onPressed: () {
                          _deleteDay(date);
                          Navigator.of(dialogContext).pop();
                        },
                        child: const Text('Remove'),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Cycle Tracker'),
      //   backgroundColor: Colors.pink,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.info_outline),
      //       onPressed: () {
      //         showDialog(
      //           context: context,
      //           builder: (BuildContext dialogContext) => AlertDialog(
      //             title: const Text('Flow Intensity Guide'),
      //             content: Column(
      //               mainAxisSize: MainAxisSize.min,
      //               children: [
      //                 _buildIntensityLegendItem(FlowIntensity.spotting),
      //                 _buildIntensityLegendItem(FlowIntensity.normal),
      //                 _buildIntensityLegendItem(FlowIntensity.heavy),
      //               ],
      //             ),
      //             actions: [
      //               TextButton(
      //                 onPressed: () => Navigator.of(dialogContext).pop(),
      //                 child: const Text('OK'),
      //               ),
      //             ],
      //           ),
      //         );
      //       },
      //     ),
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: () {
      //         setState(() {
      //           _isLoading = true;
      //         });
      //         _initializeApp();
      //       },
      //     ),
      //   ],
      // ),
      body: SafeArea(
        child: Column(
          children: [
            // Instructions section
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.pink[50],
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tap a date to log your flow intensity',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Spotting: Light pink indicator\n• Normal: Medium pink indicator\n• Heavy: Dark red indicator',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            // Calendar section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    _showIntensityDialog(selectedDay,context);
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                  },
                  calendarStyle: CalendarStyle(
                    selectedDecoration: const BoxDecoration(
                      color: Colors.pink,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.pink[100],
                      shape: BoxShape.circle,
                    ),
                    outsideDaysVisible: false,
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: true,
                    titleCentered: true,
                    formatButtonShowsNext: false,
                    formatButtonDecoration: BoxDecoration(
                      color: Colors.pink[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      final cycleDay = _cycleDays[DateTime(day.year, day.month, day.day)];
                      final hasFlow = cycleDay != null && cycleDay.flowIntensity != FlowIntensity.none;
                      
                      return Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: hasFlow ? cycleDay.flowIntensity.color : null,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              color: hasFlow ? Colors.white : Colors.black,
                              fontWeight: hasFlow ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    },
                    todayBuilder: (context, day, focusedDay) {
                      final cycleDay = _database != null ? _cycleDays[DateTime(day.year, day.month, day.day)] : null;
                      final hasFlow = cycleDay != null && cycleDay.flowIntensity != FlowIntensity.none;
                      
                      return Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: hasFlow 
                              ? cycleDay!.flowIntensity.color 
                              : Colors.pink[100],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.pink,
                            width: hasFlow ? 0 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              color: hasFlow ? Colors.white : Colors.black,
                              fontWeight: hasFlow ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            
            // Stats section
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.pink[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Tracked Days', _cycleDays.length.toString()),
                  _buildStatItem('Current Cycle', '28 days'),
                  _buildStatItem('Avg. Cycle', '29 days'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntensityLegendItem(FlowIntensity intensity) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: intensity.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(intensity.name),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _database?.close();
    super.dispose();
  }
}