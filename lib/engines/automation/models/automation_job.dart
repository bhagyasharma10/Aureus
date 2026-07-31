enum AutomationStatus {
  pending,
  running,
  completed,
  failed,
}

class AutomationJob {
  const AutomationJob({
    required this.id,
    required this.name,
    required this.status,
  });

  final String id;
  final String name;
  final AutomationStatus status;
}