import 'services/automation_service.dart';

class AutomationEngine {
  const AutomationEngine({
    this.service = const AutomationService(),
  });

  final AutomationService service;
}