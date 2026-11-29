import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() {
  runApp(const AurelHealthApp());
}

class AurelHealthApp extends StatelessWidget {
  const AurelHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurel Health',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardScreen(),
    );
  }
}
