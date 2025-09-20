import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/theme.dart';
import 'package:lunaflow/screens/main_navigation.dart';
import 'package:lunaflow/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage service
  await StorageService.initialize();
  
  runApp(const ProviderScope(child: FlowAndFitApp()));
}

class FlowAndFitApp extends StatelessWidget {
  const FlowAndFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flow & Fit',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light,
      home: const MainNavigation(),
    );
  }
}


// // A simple Flutter app to track menstrual cycles with a calendar view.
// import 'package:flutter/material.dart';
// import 'package:table_calendar/table_calendar.dart';
// import 'package:intl/intl.dart';
// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Cycle Tracker',
//       theme: ThemeData(
//         primarySwatch: Colors.pink,
//         scaffoldBackgroundColor: const Color(0xFFFDF6F0),
//       ),
//       home: const CycleTrackerScreen(),
//     );
//   }
// }

// class CycleTrackerScreen extends StatefulWidget {
//   const CycleTrackerScreen({super.key});

//   @override
//   State<CycleTrackerScreen> createState() => _CycleTrackerScreenState();
// }

// class _CycleTrackerScreenState extends State<CycleTrackerScreen> {
//   late Database _database;
//   final List<DateTime> _selectedDates = [];
//   DateTime? _startDate;
//   DateTime? _endDate;
//   DateTime _focusedDay = DateTime.now();
//   DateTime? _selectedDay;
//   CalendarFormat _calendarFormat = CalendarFormat.month;

//   @override
//   void initState() {
//     super.initState();
//     _initDatabase();
//   }

//   Future<void> _initDatabase() async {
//     _database = await openDatabase(
//       join(await getDatabasesPath(), 'cycle_tracker.db'),
//       onCreate: (db, version) {
//         return db.execute(
//           'CREATE TABLE cycles(id INTEGER PRIMARY KEY, start_date TEXT, end_date TEXT)',
//         );
//       },
//       version: 1,
//     );
//     _loadSavedDates();
//   }

//   Future<void> _loadSavedDates() async {
//     final List<Map<String, dynamic>> maps = await _database.query('cycles');
    
//     setState(() {
//       for (var map in maps) {
//         final start = DateTime.parse(map['start_date']);
//         final end = DateTime.parse(map['end_date']);
//         _addDatesInRange(start, end);
//       }
//     });
//   }

//   void _addDatesInRange(DateTime start, DateTime end) {
//     DateTime current = start;
//     while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
//       _selectedDates.add(DateTime(current.year, current.month, current.day));
//       current = current.add(const Duration(days: 1));
//     }
//   }

//   Future<void> _saveDateRange() async {
//     if (_startDate != null && _endDate != null) {
//       await _database.insert(
//         'cycles',
//         {
//           'start_date': _startDate!.toIso8601String(),
//           'end_date': _endDate!.toIso8601String(),
//         },
//       );
      
//       setState(() {
//         _addDatesInRange(_startDate!, _endDate!);
//         _startDate = null;
//         _endDate = null;
//       });
//     }
//   }

//   void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
//     setState(() {
//       _focusedDay = focusedDay;
//       _selectedDay = selectedDay;

//       if (_startDate == null) {
//         _startDate = selectedDay;
//       } else if (_endDate == null && !selectedDay.isBefore(_startDate!)) {
//         _endDate = selectedDay;
//       } else {
//         _startDate = selectedDay;
//         _endDate = null;
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Cycle Tracker'),
//         backgroundColor: Colors.pink,
//         foregroundColor: Colors.white,
//       ),
//       body: Column(
//         children: [
//           // Status section
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.pink[50],
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 Column(
//                   children: [
//                     const Text(
//                       'Start Date',
//                       style: TextStyle(fontSize: 14, color: Colors.pink),
//                     ),
//                     Text(
//                       _startDate != null
//                           ? DateFormat('MMM dd, yyyy').format(_startDate!)
//                           : 'Not selected',
//                       style: const TextStyle(
//                           fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//                 Column(
//                   children: [
//                     const Text(
//                       'End Date',
//                       style: TextStyle(fontSize: 14, color: Colors.pink),
//                     ),
//                     Text(
//                       _endDate != null
//                           ? DateFormat('MMM dd, yyyy').format(_endDate!)
//                           : 'Not selected',
//                       style: const TextStyle(
//                           fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
          
//           // Calendar section
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: TableCalendar(
//                 firstDay: DateTime.utc(2020, 1, 1),
//                 lastDay: DateTime.utc(2030, 12, 31),
//                 focusedDay: _focusedDay,
//                 calendarFormat: _calendarFormat,
//                 selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
//                 onDaySelected: _onDaySelected,
//                 onFormatChanged: (format) {
//                   setState(() {
//                     _calendarFormat = format;
//                   });
//                 },
//                 onPageChanged: (focusedDay) {
//                   _focusedDay = focusedDay;
//                 },
//                 calendarStyle: CalendarStyle(
//                   selectedDecoration: const BoxDecoration(
//                     color: Colors.pink,
//                     shape: BoxShape.circle,
//                   ),
//                   todayDecoration: BoxDecoration(
//                     color: Colors.pink[100],
//                     shape: BoxShape.circle,
//                   ),
//                   markerDecoration: BoxDecoration(
//                     color: Colors.pink[300],
//                     shape: BoxShape.circle,
//                   ),
//                   outsideDaysVisible: false,
//                   markersAutoAligned: true,
//                   markerSize: 6,
//                   markersAnchor: 0.2,
//                 ),
//                 headerStyle: HeaderStyle(
//                   formatButtonVisible: true,
//                   titleCentered: true,
//                   formatButtonShowsNext: false,
//                   formatButtonDecoration: BoxDecoration(
//                     color: Colors.pink[100],
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 calendarBuilders: CalendarBuilders(
//                   markerBuilder: (context, day, events) {
//                     if (_selectedDates.any((date) => isSameDay(date, day))) {
//                       return Positioned(
//                         right: 1,
//                         bottom: 1,
//                         child: Container(
//                           decoration: const BoxDecoration(
//                             color: Colors.red,
//                             shape: BoxShape.circle,
//                           ),
//                           width: 8,
//                           height: 8,
//                         ),
//                       );
//                     }
//                     return const SizedBox.shrink();
//                   },
//                   todayBuilder: (context, day, focusedDay) {
//                     final isSelected = _selectedDates.any((date) => isSameDay(date, day));
//                     return Container(
//                       margin: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: isSelected ? Colors.red : Colors.pink[100],
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           '${day.day}',
//                           style: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black,
//                             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                   defaultBuilder: (context, day, focusedDay) {
//                     final isSelected = _selectedDates.any((date) => isSameDay(date, day));
//                     return Container(
//                       margin: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: isSelected ? Colors.red : null,
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           '${day.day}',
//                           style: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black,
//                             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),
          
//           // Action buttons
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton(
//                   onPressed: _startDate != null && _endDate != null
//                       ? _saveDateRange
//                       : null,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.pink,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                   ),
//                   child: const Text('Save Period'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     setState(() {
//                       _startDate = null;
//                       _endDate = null;
//                     });
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.grey,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                   ),
//                   child: const Text('Clear Selection'),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }









// // import 'package:flutter/material.dart';
// // import 'package:lunaflow/screens/cycle_track_gpt_screen.dart';

// // void main() {
// //   runApp(const MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Cycle Tracker',
// //       theme: ThemeData(
// //         primarySwatch: Colors.pink,
// //         scaffoldBackgroundColor: const Color(0xFFFDF6F0),
// //       ),
// //       home: const CycleTrackerScreen(),
// //     );
// //   }
// // }

// // Flow intensity enum
