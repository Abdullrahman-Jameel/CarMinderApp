/// App-wide constants and configuration
class AppConstants {
  // App
  static const String appName = 'CarMinder';
  static const String appVersion = '2.0.0';

  // Colors
  static const int primaryColor = 0xFF304FFE;
  static const int secondaryColor = 0xFF00BCD4;
  static const int backgroundColor = 0xFFF9F9FA;

  // Durations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Reminders
  static const Map<String, String> reminderTypes = {
    'oil': 'Oil Change',
    'tireRotation': 'Tire Rotation',
    'battery': 'Battery Check',
    'insurance': 'Insurance Renewal',
    'inspection': 'Vehicle Inspection',
    'custom': 'Custom Reminder',
  };

  // Database
  static const String databaseName = 'carminder_db';
  static const int databaseVersion = 1;

  // Notifications
  static const String notificationChannelId = 'carminder_channel';
  static const String notificationChannelName = 'CarMinder Notifications';
  static const String notificationChannelDescription =
      'Notifications for car maintenance reminders';
}

/// App-wide utility extensions
extension StringExtension on String {
  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Format as currency
  String get asCurrency {
    try {
      final amount = double.parse(this);
      return '\$${amount.toStringAsFixed(2)}';
    } catch (e) {
      return '\$0.00';
    }
  }
}

/// Date/Time utilities
class DateTimeUtils {
  /// Get readable date format
  static String readableDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Get days until date
  static int daysUntil(DateTime date) {
    final now = DateTime.now();
    return date.difference(now).inDays;
  }

  /// Get days since date
  static int daysSince(DateTime date) {
    final now = DateTime.now();
    return now.difference(date).inDays;
  }
}

/// Number formatting utilities
class NumberUtils {
  /// Format mileage with commas
  static String formatMileage(int mileage) {
    return mileage.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (Match m) => ',',
        );
  }

  /// Format currency
  static String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  /// Format percentage
  static String formatPercentage(double value) {
    return '${(value * 100).toStringAsFixed(1)}%';
  }
}

/// Validation utilities
class ValidationUtils {
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  static bool isValidPhoneNumber(String phone) {
    return RegExp(r'^\+?[\d\s-()]{10,}$').hasMatch(phone);
  }

  static bool isValidLicensePlate(String plate) {
    // Basic validation - adjust based on your region
    return plate.length >= 3 && plate.length <= 12;
  }
}
