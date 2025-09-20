import 'package:intl/intl.dart';

class DateUtils {
  // Date formatters
  static final DateFormat _fullDateFormatter = DateFormat('EEEE, MMMM d, y');
  static final DateFormat _shortDateFormatter = DateFormat('MMM d');
  static final DateFormat _monthYearFormatter = DateFormat('MMMM y');
  static final DateFormat _dayMonthFormatter = DateFormat('d MMM');
  static final DateFormat _timeFormatter = DateFormat('HH:mm');
  static final DateFormat _dateOnlyFormatter = DateFormat('yyyy-MM-dd');

  // Format date as "Monday, January 15, 2024"
  static String formatFullDate(DateTime date) {
    return _fullDateFormatter.format(date);
  }

  // Format date as "Jan 15"
  static String formatShortDate(DateTime date) {
    return _shortDateFormatter.format(date);
  }

  // Format date as "January 2024"
  static String formatMonthYear(DateTime date) {
    return _monthYearFormatter.format(date);
  }

  // Format date as "15 Jan"
  static String formatDayMonth(DateTime date) {
    return _dayMonthFormatter.format(date);
  }

  // Format time as "14:30"
  static String formatTime(DateTime dateTime) {
    return _timeFormatter.format(dateTime);
  }

  // Format date for storage as "2024-01-15"
  static String formatDateForStorage(DateTime date) {
    return _dateOnlyFormatter.format(date);
  }

  // Get relative date string ("Today", "Yesterday", "3 days ago", etc.)
  static String getRelativeDateString(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final difference = today.difference(dateOnly).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference == -1) return 'Tomorrow';
    if (difference > 1 && difference <= 7) return '$difference days ago';
    if (difference < -1 && difference >= -7) return 'In ${-difference} days';
    
    return formatShortDate(date);
  }

  // Get days until date (positive for future, negative for past)
  static int getDaysUntil(DateTime targetDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return target.difference(today).inDays;
  }

  // Get days since date (positive for past, negative for future)
  static int getDaysSince(DateTime pastDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final past = DateTime(pastDate.year, pastDate.month, pastDate.day);
    return today.difference(past).inDays;
  }

  // Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  // Check if date is in the past (not including today)
  static bool isPast(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    return dateOnly.isBefore(today);
  }

  // Check if date is in the future (not including today)
  static bool isFuture(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    return dateOnly.isAfter(today);
  }

  // Get start of day
  static DateTime getStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get end of day
  static DateTime getEndOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  // Get start of week (Monday)
  static DateTime getStartOfWeek(DateTime date) {
    final startOfDay = getStartOfDay(date);
    return startOfDay.subtract(Duration(days: date.weekday - 1));
  }

  // Get end of week (Sunday)
  static DateTime getEndOfWeek(DateTime date) {
    final startOfWeek = getStartOfWeek(date);
    return getEndOfDay(startOfWeek.add(const Duration(days: 6)));
  }

  // Get start of month
  static DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  // Get end of month
  static DateTime getEndOfMonth(DateTime date) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    return getEndOfDay(nextMonth.subtract(const Duration(days: 1)));
  }

  // Get list of dates in a range
  static List<DateTime> getDateRange(DateTime startDate, DateTime endDate) {
    final dates = <DateTime>[];
    var currentDate = getStartOfDay(startDate);
    final end = getStartOfDay(endDate);

    while (currentDate.isBefore(end) || currentDate.isAtSameMomentAs(end)) {
      dates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    return dates;
  }

  // Get week number in year
  static int getWeekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final daysSinceStart = date.difference(startOfYear).inDays;
    return (daysSinceStart / 7).ceil();
  }

  // Add months to date (handles month overflow)
  static DateTime addMonths(DateTime date, int months) {
    int newMonth = date.month + months;
    int newYear = date.year;

    while (newMonth > 12) {
      newMonth -= 12;
      newYear++;
    }

    while (newMonth < 1) {
      newMonth += 12;
      newYear--;
    }

    // Handle day overflow (e.g., Jan 31 + 1 month = Feb 28/29)
    int newDay = date.day;
    final daysInNewMonth = DateTime(newYear, newMonth + 1, 0).day;
    if (newDay > daysInNewMonth) {
      newDay = daysInNewMonth;
    }

    return DateTime(newYear, newMonth, newDay, date.hour, date.minute, date.second, date.millisecond);
  }

  // Get age from birth date
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }

  // Parse date string safely
  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // Get ordinal suffix for day (1st, 2nd, 3rd, 4th, etc.)
  static String getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    
    switch (day % 10) {
      case 1: return '${day}st';
      case 2: return '${day}nd';
      case 3: return '${day}rd';
      default: return '${day}th';
    }
  }

  // Get month name
  static String getMonthName(int month) {
    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return monthNames[month - 1];
  }

  // Get day name
  static String getDayName(int weekday) {
    const dayNames = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 
      'Friday', 'Saturday', 'Sunday'
    ];
    return dayNames[weekday - 1];
  }

  // Get short day name
  static String getShortDayName(int weekday) {
    const shortDayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return shortDayNames[weekday - 1];
  }
}