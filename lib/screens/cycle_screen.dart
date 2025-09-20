import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/widgets/common/custom_app_bar.dart';
import 'package:lunaflow/providers/app_providers.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:lunaflow/utils/date_utils.dart' as date_utils;

class CycleScreen extends ConsumerStatefulWidget {
  const CycleScreen({super.key});

  @override
  ConsumerState<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends ConsumerState<CycleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final cycleData = ref.watch(cycleDataProvider);
    final prediction = ref.watch(currentPredictionProvider);

    return Scaffold(
      backgroundColor: PastelColors.cream,
      appBar: const CustomAppBar(
        title: 'Cycle Tracking',
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current status card
            if (prediction != null) _buildCurrentStatusCard(prediction),
            const SizedBox(height: AppConstants.spacingL),
            
            // Calendar
            _buildCalendar(),
            const SizedBox(height: AppConstants.spacingL),
            
            // Quick actions
            _buildQuickActions(),
            const SizedBox(height: AppConstants.spacingL),
            
            // Recent history
            _buildRecentHistory(cycleData),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showLogPeriodDialog,
        backgroundColor: PastelColors.pink,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCurrentStatusCard(dynamic prediction) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PastelColors.pink.withOpacity(0.1),
            PastelColors.teal.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(
          color: PastelColors.pink.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Current Phase',
            style: AppTextStyles.titleMedium.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            prediction.currentPhase.displayName,
            style: AppTextStyles.headlineLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPredictionItem(
                'Next Period',
                date_utils.DateUtils.formatShortDate(prediction.nextPeriodDate),
                '${prediction.daysUntilNextPeriod} days',
                Icons.water_drop,
                PastelColors.pink,
              ),
              _buildPredictionItem(
                'Ovulation',
                date_utils.DateUtils.formatShortDate(prediction.ovulationDate),
                date_utils.DateUtils.getRelativeDateString(prediction.ovulationDate),
                Icons.favorite,
                PastelColors.teal,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionItem(String title, String date, String relative, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingS),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Icon(
            icon,
            size: AppConstants.iconM,
            color: PastelColors.charcoal,
          ),
        ),
        const SizedBox(height: AppConstants.spacingS),
        Text(
          title,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        Text(
          date,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          relative,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
          outsideDaysVisible: false,
          weekendTextStyle: AppTextStyles.bodyMedium,
          holidayTextStyle: AppTextStyles.bodyMedium,
          selectedDecoration: const BoxDecoration(
            color: PastelColors.teal,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: PastelColors.pink.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: PastelColors.pink,
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: PastelColors.lavender.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          formatButtonTextStyle: AppTextStyles.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.headlineMedium,
        ),
        const SizedBox(height: AppConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Log Period',
                Icons.water_drop,
                PastelColors.pink,
                _showLogPeriodDialog,
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: _buildActionButton(
                'Add Symptoms',
                Icons.add_circle,
                PastelColors.teal,
                _showSymptomsDialog,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingM),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Icon(
                icon,
                size: AppConstants.iconL,
                color: PastelColors.charcoal,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              title,
              style: AppTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHistory(List<dynamic> cycleData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Cycles',
          style: AppTextStyles.headlineMedium,
        ),
        const SizedBox(height: AppConstants.spacingM),
        if (cycleData.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: AppConstants.iconXL,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  Text(
                    'No cycle data yet',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    'Start tracking your cycle by logging your period',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ...cycleData.take(3).map((cycle) => Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
            child: _buildCycleHistoryItem(cycle),
          )),
      ],
    );
  }

  Widget _buildCycleHistoryItem(dynamic cycle) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              color: PastelColors.pink.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(
              Icons.water_drop,
              size: AppConstants.iconS,
              color: PastelColors.charcoal,
            ),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date_utils.DateUtils.formatShortDate(cycle.periodStart),
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Cycle length: ${cycle.cycleLength} days',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            cycle.flowIntensity.displayName,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogPeriodDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Period logging coming soon!'),
        backgroundColor: PastelColors.teal,
      ),
    );
  }

  void _showSymptomsDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Symptom tracking coming soon!'),
        backgroundColor: PastelColors.teal,
      ),
    );
  }
}

































// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:lunaflow/utils/constants.dart';
// import 'package:lunaflow/widgets/common/custom_app_bar.dart';
// import 'package:lunaflow/providers/app_providers.dart';
// import 'package:table_calendar/table_calendar.dart';
// import 'package:lunaflow/utils/date_utils.dart' as date_utils;

// class CycleScreen extends ConsumerStatefulWidget {
//   const CycleScreen({super.key});

//   @override
//   ConsumerState<CycleScreen> createState() => _CycleScreenState();
// }

// class _CycleScreenState extends ConsumerState<CycleScreen> {
//   DateTime _focusedDay = DateTime.now();
//   DateTime? _selectedDay;
//   CalendarFormat _calendarFormat = CalendarFormat.month;

//   @override
//   void initState() {
//     super.initState();
//     _selectedDay = DateTime.now();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cycleData = ref.watch(cycleDataProvider);
//     final prediction = ref.watch(currentPredictionProvider);

//     return Scaffold(
//       backgroundColor: PastelColors.cream,
//       appBar: const CustomAppBar(
//         title: 'Cycle Tracking',
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(AppConstants.spacingM),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Current status card
//             if (prediction != null) _buildCurrentStatusCard(prediction),
//             const SizedBox(height: AppConstants.spacingL),
            
//             // Calendar
//             _buildCalendar(),
//             const SizedBox(height: AppConstants.spacingL),
            
//             // Quickf actions
//             _buildQuickActions(),
//             const SizedBox(height: AppConstants.spacingL),
            
//             // Recent history
//             _buildRecentHistory(cycleData),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _showLogPeriodDialog,
//         backgroundColor: PastelColors.pink,
//         foregroundColor: Colors.white,
//         child: const Icon(Icons.add),
//       ),
//     );
//   }

//   Widget _buildCurrentStatusCard(prediction) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(AppConstants.spacingL),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             PastelColors.pink.withValues(alpha: 0.1),
//             PastelColors.teal.withValues(alpha: 0.1),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(AppConstants.radiusL),
//         border: Border.all(
//           color: PastelColors.pink.withValues(alpha: 0.2),
//           width: 1,
//         ),
//       ),
//       child: Column(
//         children: [
//           Text(
//             'Current Phase',
//             style: AppTextStyles.titleMedium.copyWith(
//               color: Colors.grey[600],
//             ),
//           ),
//           const SizedBox(height: AppConstants.spacingS),
//           Text(
//             prediction.currentPhase.displayName,
//             style: AppTextStyles.headlineLarge.copyWith(
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: AppConstants.spacingM),
          
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _buildPredictionItem(
//                 'Next Period',
//                 date_utils.DateUtils.formatShortDate(prediction.nextPeriodDate),
//                 '${prediction.daysUntilNextPeriod} days',
//                 Icons.water_drop,
//                 PastelColors.pink,
//               ),
//               _buildPredictionItem(
//                 'Ovulation',
//                 date_utils.DateUtils.formatShortDate(prediction.ovulationDate),
//                 date_utils.DateUtils.getRelativeDateString(prediction.ovulationDate),
//                 Icons.favorite,
//                 PastelColors.teal,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPredictionItem(String title, String date, String relative, IconData icon, Color color) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(AppConstants.spacingS),
//           decoration: BoxDecoration(
//             color: color.withValues(alpha: 0.2),
//             borderRadius: BorderRadius.circular(AppConstants.radiusS),
//           ),
//           child: Icon(
//             icon,
//             size: AppConstants.iconM,
//             color: PastelColors.charcoal,
//           ),
//         ),
//         const SizedBox(height: AppConstants.spacingS),
//         Text(
//           title,
//           style: AppTextStyles.caption,
//           textAlign: TextAlign.center,
//         ),
//         Text(
//           date,
//           style: AppTextStyles.titleMedium.copyWith(
//             fontWeight: FontWeight.w600,
//           ),
//           textAlign: TextAlign.center,
//         ),
//         Text(
//           relative,
//           style: AppTextStyles.caption,
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildCalendar() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(AppConstants.radiusM),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TableCalendar<void>(
//         firstDay: DateTime.utc(2020, 1, 1),
//         lastDay: DateTime.utc(2030, 12, 31),
//         focusedDay: _focusedDay,
//         calendarFormat: _calendarFormat,
//         selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
//         onDaySelected: _onDaySelected,
//         onFormatChanged: (format) {
//           if (_calendarFormat != format) {
//             setState(() {
//               _calendarFormat = format;
//             });
//           }
//         },
//         onPageChanged: (focusedDay) {
//           _focusedDay = focusedDay;
//         },
//         calendarStyle: CalendarStyle(
//           outsideDaysVisible: false,
//           weekendTextStyle: AppTextStyles.bodyMedium,
//           holidayTextStyle: AppTextStyles.bodyMedium,
//           selectedDecoration: BoxDecoration(
//             color: PastelColors.teal,
//             shape: BoxShape.circle,
//           ),
//           todayDecoration: BoxDecoration(
//             color: PastelColors.pink.withValues(alpha: 0.3),
//             shape: BoxShape.circle,
//           ),
//           markerDecoration: BoxDecoration(
//             color: PastelColors.pink,
//             shape: BoxShape.circle,
//           ),
//         ),
//         headerStyle: HeaderStyle(
//           formatButtonVisible: true,
//           titleCentered: true,
//           formatButtonShowsNext: false,
//           formatButtonDecoration: BoxDecoration(
//             color: PastelColors.lavender.withValues(alpha: 0.2),
//             borderRadius: BorderRadius.circular(AppConstants.radiusS),
//           ),
//           formatButtonTextStyle: AppTextStyles.bodyMedium,
//         ),
//       ),
//     );
//   }

//   Widget _buildQuickActions() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Quick Actions',
//           style: AppTextStyles.headlineMedium,
//         ),
//         const SizedBox(height: AppConstants.spacingM),
//         Row(
//           children: [
//             Expanded(
//               child: _buildActionButton(
//                 'Log Period',
//                 Icons.water_drop,
//                 PastelColors.pink,
//                 _showLogPeriodDialog,
//               ),
//             ),
//             const SizedBox(width: AppConstants.spacingM),
//             Expanded(
//               child: _buildActionButton(
//                 'Add Symptoms',
//                 Icons.add_circle,
//                 PastelColors.teal,
//                 _showSymptomsDialog,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(AppConstants.spacingL),
//         decoration: BoxDecoration(
//           color: color.withValues(alpha: 0.1),
//           borderRadius: BorderRadius.circular(AppConstants.radiusM),
//           border: Border.all(
//             color: color.withValues(alpha: 0.3),
//             width: 1,
//           ),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(AppConstants.spacingM),
//               decoration: BoxDecoration(
//                 color: color.withValues(alpha: 0.2),
//                 borderRadius: BorderRadius.circular(AppConstants.radiusS),
//               ),
//               child: Icon(
//                 icon,
//                 size: AppConstants.iconL,
//                 color: PastelColors.charcoal,
//               ),
//             ),
//             const SizedBox(height: AppConstants.spacingS),
//             Text(
//               title,
//               style: AppTextStyles.titleMedium,
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRecentHistory(List cycleData) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Recent Cycles',
//           style: AppTextStyles.headlineMedium,
//         ),
//         const SizedBox(height: AppConstants.spacingM),
//         if (cycleData.isEmpty)
//           Container(
//             padding: const EdgeInsets.all(AppConstants.spacingL),
//             decoration: BoxDecoration(
//               color: Colors.grey[50],
//               borderRadius: BorderRadius.circular(AppConstants.radiusM),
//             ),
//             child: Center(
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.calendar_month_outlined,
//                     size: AppConstants.iconXL,
//                     color: Colors.grey[400],
//                   ),
//                   const SizedBox(height: AppConstants.spacingM),
//                   Text(
//                     'No cycle data yet',
//                     style: AppTextStyles.titleMedium.copyWith(
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                   const SizedBox(height: AppConstants.spacingS),
//                   Text(
//                     'Start tracking your cycle by logging your period',
//                     style: AppTextStyles.bodyMedium.copyWith(
//                       color: Colors.grey[500],
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           )
//         else
//           ...cycleData.take(3).map((cycle) => Padding(
//             padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
//             child: _buildCycleHistoryItem(cycle),
//           )),
//       ],
//     );
//   }

//   Widget _buildCycleHistoryItem(cycle) {
//     return Container(
//       padding: const EdgeInsets.all(AppConstants.spacingM),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(AppConstants.radiusM),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(AppConstants.spacingS),
//             decoration: BoxDecoration(
//               color: PastelColors.pink.withValues(alpha: 0.2),
//               borderRadius: BorderRadius.circular(AppConstants.radiusS),
//             ),
//             child: Icon(
//               Icons.water_drop,
//               size: AppConstants.iconS,
//               color: PastelColors.charcoal,
//             ),
//           ),
//           const SizedBox(width: AppConstants.spacingM),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   date_utils.DateUtils.formatShortDate(cycle.periodStart),
//                   style: AppTextStyles.titleMedium.copyWith(
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 Text(
//                   'Cycle length: ${cycle.cycleLength} days',
//                   style: AppTextStyles.bodySmall.copyWith(
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Text(
//             cycle.flowIntensity.displayName,
//             style: AppTextStyles.bodyMedium.copyWith(
//               color: Colors.grey[600],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
//     if (!isSameDay(_selectedDay, selectedDay)) {
//       setState(() {
//         _selectedDay = selectedDay;
//         _focusedDay = focusedDay;
//       });
//     }
//   }

//   void _showLogPeriodDialog() {

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Period logging coming soon!'),
//         backgroundColor: PastelColors.teal,
//       ),
//     );
//   }

//   void _showSymptomsDialog() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Symptom tracking coming soon!'),
//         backgroundColor: PastelColors.teal,
//       ),
//     );
//   }
// }