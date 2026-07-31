import '../models/automation_job.dart';

class AutomationService {
  const AutomationService();

  bool canRun(AutomationJob job) {
    return job.status == AutomationStatus.pending;
  }
}