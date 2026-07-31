import 'services/conflict_service.dart';

class ConflictEngine {
  const ConflictEngine({
    this.service = const ConflictService(),
  });

  final ConflictService service;
}