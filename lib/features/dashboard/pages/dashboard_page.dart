import 'package:flutter/material.dart';

import '../layouts/dashboard_layout.dart';
import '../widgets/aureus_header.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AureusHeader(title: 'Dashboard', showGreeting: true),
      body: const DashboardLayout(),
    );
  }
}