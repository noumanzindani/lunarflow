import 'package:lunaflow/utils/constants.dart';

class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    
    if (value.length < ValidationConstants.minNameLength) {
      return 'Name must be at least ${ValidationConstants.minNameLength} characters';
    }
    
    if (value.length > ValidationConstants.maxNameLength) {
      return 'Name must be less than ${ValidationConstants.maxNameLength} characters';
    }
    
    return null;
  }

  // Height validation
  static String? validateHeight(String? value) {
    if (value == null || value.isEmpty) {
      return 'Height is required';
    }
    
    final height = double.tryParse(value);
    if (height == null) {
      return 'Please enter a valid number';
    }
    
    if (height < ValidationConstants.minHeight) {
      return 'Height must be at least ${ValidationConstants.minHeight} cm';
    }
    
    if (height > ValidationConstants.maxHeight) {
      return 'Height must be less than ${ValidationConstants.maxHeight} cm';
    }
    
    return null;
  }

  // Weight validation
  static String? validateWeight(String? value) {
    if (value == null || value.isEmpty) {
      return 'Weight is required';
    }
    
    final weight = double.tryParse(value);
    if (weight == null) {
      return 'Please enter a valid number';
    }
    
    if (weight < ValidationConstants.minWeight) {
      return 'Weight must be at least ${ValidationConstants.minWeight} kg';
    }
    
    if (weight > ValidationConstants.maxWeight) {
      return 'Weight must be less than ${ValidationConstants.maxWeight} kg';
    }
    
    return null;
  }

  // Cycle length validation
  static String? validateCycleLength(String? value) {
    if (value == null || value.isEmpty) {
      return 'Cycle length is required';
    }
    
    final length = int.tryParse(value);
    if (length == null) {
      return 'Please enter a valid number';
    }
    
    if (length < ValidationConstants.minCycleLength) {
      return 'Cycle length must be at least ${ValidationConstants.minCycleLength} days';
    }
    
    if (length > ValidationConstants.maxCycleLength) {
      return 'Cycle length must be less than ${ValidationConstants.maxCycleLength} days';
    }
    
    return null;
  }

  // Period length validation
  static String? validatePeriodLength(String? value) {
    if (value == null || value.isEmpty) {
      return 'Period length is required';
    }
    
    final length = int.tryParse(value);
    if (length == null) {
      return 'Please enter a valid number';
    }
    
    if (length < ValidationConstants.minPeriodLength) {
      return 'Period length must be at least ${ValidationConstants.minPeriodLength} day';
    }
    
    if (length > ValidationConstants.maxPeriodLength) {
      return 'Period length must be less than ${ValidationConstants.maxPeriodLength} days';
    }
    
    return null;
  }

  // Age validation
  static String? validateAge(DateTime? birthDate) {
    if (birthDate == null) {
      return 'Birth date is required';
    }
    
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    if (age < ValidationConstants.minAge) {
      return 'You must be at least ${ValidationConstants.minAge} years old';
    }
    
    if (age > ValidationConstants.maxAge) {
      return 'Age must be less than ${ValidationConstants.maxAge} years';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String? originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  // Phone number validation
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }
    
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    
    return null;
  }

  // Notes validation
  static String? validateNotes(String? value, {int maxLength = 500}) {
    if (value == null || value.isEmpty) {
      return null; // Notes are optional
    }
    
    if (value.length > maxLength) {
      return 'Notes must be less than $maxLength characters';
    }
    
    return null;
  }

  // Energy level validation (1-10 scale)
  static String? validateEnergyLevel(int? value) {
    if (value == null) {
      return 'Please select an energy level';
    }
    
    if (value < 1 || value > 10) {
      return 'Energy level must be between 1 and 10';
    }
    
    return null;
  }

  // Pain level validation (0-10 scale)
  static String? validatePainLevel(int? value) {
    if (value == null) {
      return null; // Pain level is optional
    }
    
    if (value < 0 || value > 10) {
      return 'Pain level must be between 0 and 10';
    }
    
    return null;
  }
}