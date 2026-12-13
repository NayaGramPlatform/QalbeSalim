import 'package:flutter/material.dart';
import '../screens/smart_reminder_center_screen.dart';

/// Opens the dedicated Qalbe Salim Smart Reminder Center (Part 6).
void showNotificationCenterSheet(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SmartReminderCenterScreen()),
  );
}
