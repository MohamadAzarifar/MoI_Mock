import '../entities/entity.dart';

abstract interface class CaseRepository {
  List<Entity> get myCases;
  Entity? caseById(String id);
  Stream<List<Entity>> watchMyCases();
  Future<Entity> submitDraft(
    String id, {
    required bool confirmed,
    bool incidentConfirmed = false,
  });
  Future<void> transitionCase(
    String id,
    String next, {
    String explanation = '',
  });
  List<Entity> timeline(String id);
}

abstract interface class IssueRepository {
  Future<Entity> createDraft({
    String serviceId = 'SRV-002',
    String caseType = 'serviceApplication',
    Map<String, dynamic> values = const {},
  });
  Future<void> saveDraft(String id, Map<String, dynamic> values);
}

abstract interface class AssistantEngine {
  Future<Entity> handleTurn(String conversationId, String text);
  Future<Entity> startConversation({
    String contextRoute = '',
    String contextId = '',
  });
}
