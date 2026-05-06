// lib/utils/constants.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color primaryLight = Color(0xFF9D97FF);

  // Backgrounds
  static const Color scaffoldBg = Color(0xFF0F0E1A);
  static const Color cardBg = Color(0xFF1C1B2E);
  static const Color surfaceBg = Color(0xFF252438);

  // Crowd Level Colors
  static const Color safe = Color(0xFF4CAF50);
  static const Color moderate = Color(0xFFFF9800);
  static const Color full = Color(0xFFF44336);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0AECB);
  static const Color textMuted = Color(0xFF6B6880);

  // Status
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF4B44CC), Color(0xFF6C63FF), Color(0xFF8B84FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppStrings {
  static const String appName = 'EventManager';
  static const String eventSetup = 'Event Setup';
  static const String checkIn = 'Check-in';
  static const String dashboard = 'Dashboard';
  static const String logs = 'Attendee Logs';

  // Event Setup
  static const String createEvent = 'Create Event';
  static const String eventName = 'Event Name';
  static const String eventDate = 'Event Date & Time';
  static const String maxCapacity = 'Max Capacity';
  static const String previousEvents = 'Previous Events';
  static const String noEvents = 'No events created yet';

  // Check-in
  static const String scanQr = 'Scan QR Code';
  static const String manualEntry = 'Manual Entry';
  static const String participantId = 'Participant ID';
  static const String checkInBtn = 'Check In';
  static const String tapToScan = 'Tap to scan QR code';
  static const String noEventSelected = 'No event selected. Please create or select an event first.';

  // Check-in Results
  static const String checkInSuccess = '✅ Check-in Successful!';
  static const String alreadyCheckedIn = '⚠️ Already Checked In';
  static const String participantNotFound = '❌ Participant Not Found';
  static const String capacityFull = '🚫 Event at Full Capacity';
  static const String noEventResult = '📋 No Event Selected';

  // Dashboard
  static const String totalRegistered = 'Total Registered';
  static const String checkedIn = 'Checked In';
  static const String remaining = 'Remaining';
  static const String crowdStatus = 'Crowd Status';
  static const String recentCheckIns = 'Recent Check-ins';
  static const String noCheckIns = 'No check-ins yet';
  static const String quickActions = 'Quick Actions';

  // Logs
  static const String searchParticipants = 'Search participants...';
  static const String showCheckedInOnly = 'Checked-in Only';
  static const String noParticipants = 'No participants found';

  // Crowd Levels
  static const String safe = 'Safe';
  static const String moderate = 'Moderate';
  static const String full = 'Full';
}

class AppDimensions {
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;

  static const double elevationCard = 2.0;
  static const double elevationModal = 8.0;
  static const double elevationButton = 4.0;

  // Shadow definitions
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 12.0,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 8.0,
      offset: Offset(0, 2),
    ),
  ];
}
