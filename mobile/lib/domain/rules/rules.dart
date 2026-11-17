import '../../core/localization/catalog.dart';
import '../entities/entity.dart';

class DemoFailure implements Exception {
  const DemoFailure(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => message;
}

String normalizePersian(String input) {
  var value = input
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ى', 'ی')
      .replaceAll('ك', 'ک');
  value = value
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll('\u200c', ' ');
  for (var i = 0; i < 10; i++) {
    value = value
        .replaceAll(L.message018[i], '$i')
        .replaceAll(L.message676[i], '$i');
  }
  return value.replaceAll(RegExp(r'\s+'), ' ').trim();
}

const caseTransitions = <String, List<String>>{
  'draft': ['submitted', 'cancelled'],
  'submitted': ['routed', 'underReview', 'cancelled'],
  'routed': ['underReview', 'actionRequired', 'cancelled'],
  'underReview': ['actionRequired', 'resolved', 'cancelled'],
  'actionRequired': ['underReview', 'cancelled'],
  'resolved': ['closed', 'underReview'],
  'closed': [],
  'cancelled': [],
};

void validateTransition(String from, String to, {String explanation = ''}) {
  if (!(caseTransitions[from] ?? []).contains(to) ||
      (from == 'resolved' &&
          to == 'underReview' &&
          explanation.trim().length < 10)) {
    throw const DemoFailure('validation', L.message677);
  }
}

String? validateField(Entity field, String value) {
  final clean = normalizePersian(value);
  final meaningful = clean.replaceAll(RegExp(r'[^\u0600-\u06FFa-z0-9]'), '');
  if (field.flag('required') && meaningful.isEmpty) return L.message678;
  if (meaningful.isNotEmpty && meaningful.length < field.number('min', 1)) {
    return L.message679(field.number('min', 1));
  }
  if (value.length > field.number('max', 1000)) return L.message680;
  return null;
}

class RoutingOutcome {
  const RoutingOutcome(this.authorityId, this.explanation, this.ruleId);
  final String authorityId;
  final String explanation;
  final String ruleId;
  bool get needsHumanReview => authorityId == 'AUTH-UNKNOWN';
}

RoutingOutcome routeIssue(List<Entity> rules, String category, String region) {
  final candidates =
      rules
          .where((r) => r.text('category') == category && r.regionId == region)
          .toList()
        ..sort((a, b) => b.number('priority').compareTo(a.number('priority')));
  if (candidates.isEmpty) {
    return const RoutingOutcome('AUTH-UNKNOWN', L.message681, 'NO-MATCH');
  }
  final rule = candidates.first;
  return RoutingOutcome(
    rule.text('authorityId'),
    rule.text('explanation'),
    rule.id,
  );
}
