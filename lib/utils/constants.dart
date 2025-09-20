import 'package:flutter/material.dart';

// App constants
class AppConstants {
  static const String appName = 'Flow & Fit';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Your serene companion for holistic well-being';

  // Navigation
  static const Duration navigationTransitionDuration = Duration(milliseconds: 300);
  
  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Icon sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 40.0;

  // Card dimensions
  static const double cardElevation = 2.0;
  static const double cardBorderRadius = radiusM;
  static const EdgeInsets cardPadding = EdgeInsets.all(spacingM);

  // Button dimensions
  static const double buttonHeight = 48.0;
  static const double buttonBorderRadius = radiusM;
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: spacingL,
    vertical: spacingM,
  );
}

// Pastel color palette
class PastelColors {
  static const Color pink = Color(0xFFFFB6C1); // Light Pink
  static const Color lavender = Color(0xFFE6E6FA); // Lavender
  static const Color teal = Color(0xFFB0E0E6); // Powder Blue/Teal
  static const Color mint = Color(0xFFF0FFF0); // Mint
  static const Color peach = Color(0xFFFFE4E1); // Misty Rose/Peach
  static const Color cream = Color(0xFFFAFAFA); // Off-white
  static const Color softGray = Color(0xFFF5F5F5); // Soft gray
  static const Color charcoal = Color(0xFF2D2D2D); // Dark text

  // Cycle phase colors
  static const Color menstrualColor = pink;
  static const Color follicularColor = lavender;
  static const Color ovulationColor = teal;
  static const Color lutealColor = mint;

  // Status colors
  static const Color successColor = Color(0xFF90EE90); // Light Green
  static const Color warningColor = Color(0xFFFFA07A); // Light Salmon
  static const Color errorColor = Color(0xFFFF6B6B); // Soft Red
  static const Color infoColor = Color(0xFF87CEEB); // Sky Blue
}

// Text styles
class AppTextStyles {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: PastelColors.charcoal,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: PastelColors.charcoal,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: PastelColors.charcoal,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: PastelColors.charcoal,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: PastelColors.charcoal,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: PastelColors.charcoal,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: PastelColors.charcoal,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: PastelColors.charcoal,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: PastelColors.charcoal,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: PastelColors.charcoal,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.grey,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    color: Colors.grey,
  );
}

// Icon constants
class AppIcons {
  static const IconData home = Icons.home_outlined;
  static const IconData homeSelected = Icons.home;
  static const IconData cycle = Icons.calendar_month_outlined;
  static const IconData cycleSelected = Icons.calendar_month;
  static const IconData fitness = Icons.fitness_center_outlined;
  static const IconData fitnessSelected = Icons.fitness_center;
  static const IconData wellness = Icons.spa_outlined;
  static const IconData wellnessSelected = Icons.spa;
  static const IconData profile = Icons.person_outline;
  static const IconData profileSelected = Icons.person;

  // Feature icons
  static const IconData period = Icons.water_drop_outlined;
  static const IconData ovulation = Icons.favorite_outline;
  static const IconData mood = Icons.sentiment_satisfied_outlined;
  static const IconData workout = Icons.directions_run;
  static const IconData sleep = Icons.bedtime_outlined;
  static const IconData weight = Icons.monitor_weight_outlined;
  static const IconData water = Icons.local_drink_outlined;
  static const IconData notification = Icons.notifications_outlined;
  static const IconData settings = Icons.settings_outlined;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData insights = Icons.analytics_outlined;
  static const IconData add = Icons.add_circle_outline;
  static const IconData edit = Icons.edit_outlined;
  static const IconData delete = Icons.delete_outline;
  static const IconData save = Icons.check_circle_outline;
}

// Validation constants
class ValidationConstants {
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const double minHeight = 100.0; // cm
  static const double maxHeight = 250.0; // cm
  static const double minWeight = 30.0; // kg
  static const double maxWeight = 300.0; // kg
  static const int minCycleLength = 21;
  static const int maxCycleLength = 45;
  static const int minPeriodLength = 1;
  static const int maxPeriodLength = 10;
  static const int minAge = 12;
  static const int maxAge = 60;
}

// Sample data for testing
class SampleData {
  static final List<String> moodSamples = [
    'Happy', 'Calm', 'Energetic', 'Tired', 'Stressed', 
    'Anxious', 'Confident', 'Sad', 'Excited', 'Peaceful'
  ];

  static final List<String> workoutSamples = [
    'Morning Yoga', 'Cardio Blast', 'Strength Training', 
    'Pilates Core', 'Evening Walk', 'HIIT Session',
    'Stretching', 'Dance Workout', 'Swimming', 'Cycling'
  ];

  static final List<String> symptomSamples = [
    'Cramps', 'Headache', 'Bloating', 'Breast tenderness',
    'Back pain', 'Fatigue', 'Mood swings', 'Nausea',
    'Sleep issues', 'Food cravings'
  ];
}