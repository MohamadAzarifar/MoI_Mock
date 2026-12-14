import '../../../core/localization/catalog.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/entities/entity.dart';
import '../../../domain/repositories/contracts.dart';
import '../../../domain/rules/rules.dart';
import '../../../core/localization/formatters.dart';

/// Deterministic local dialogue engine. It can create drafts, never submit them.
class LocalAssistantEngine implements AssistantEngine {
  LocalAssistantEngine(this.repository);
  final DemoRepository repository;
  @override
  Future<Entity> startConversation({
    String contextRoute = '',
    String contextId = '',
  }) => repository.createConversation(
    contextRoute: contextRoute,
    contextId: contextId,
  );
  Map<String, dynamic> prompt(String label, String command) => {
    'kind': 'prompt',
    'title': label,
    'command': command,
  };
  Map<String, dynamic> link(String kind, String id, String route) => {
    'kind': kind,
    'id': id,
    'route': route,
  };
  Future<Entity> respond(
    Entity c,
    String text, {
    String state = 'presenting_options',
    String? intent,
    List<Map<String, dynamic>> cards = const [],
    Map<String, dynamic> values = const {},
  }) async {
    await repository.appendChat(
      c.id,
      sender: 'assistant',
      text: text,
      cards: cards,
      session: {'state': state, 'intent': ?intent, ...values},
    );
    return repository.get('conversation', c.id)!;
  }

  String classify(String input) {
    final q = normalizePersian(input);
    if (q.contains(normalizePersian(L.residenceIntent))) {
      return 'discover_service';
    }
    if ([
      L.message045,
      L.message046,
      L.message047,
      L.message048,
      L.message049,
      L.message050,
    ].any(q.contains)) {
      return 'report_local_issue';
    }
    if ([L.message051, L.message052, L.message053].any(q.contains)) {
      return 'track_case';
    }
    if ([
      L.message054,
      L.message055,
      L.message056,
      L.message057,
    ].any(q.contains)) {
      return 'fill_form';
    }
    if (q.contains(L.message058) || q.contains(L.message059)) {
      return 'book_appointment';
    }
    if ([L.message060, L.message061, L.message062].any(q.contains)) {
      return 'find_center';
    }
    if ([L.message063, L.message064, L.message065].any(q.contains)) {
      return 'explain_alert';
    }
    if ([
      L.message066,
      L.message067,
      L.message068,
      L.message069,
      L.message070,
    ].any(q.contains)) {
      return 'discover_service';
    }
    return 'unsupported';
  }

  String? _validate(String serviceId, String fieldId, String value) {
    final service = repository.get('service', serviceId)!;
    final schema = repository.get('schema', service.text('schemaId'))!;
    final definition = Map<String, dynamic>.from(
      schema.items('fields').firstWhere((e) => (e as Map)['id'] == fieldId)
          as Map,
    );
    return validateField(Entity('field', fieldId, definition), value);
  }

  String _category(String q) => q.contains(L.message047)
      ? 'lighting'
      : q.contains(L.message048)
      ? 'road'
      : q.contains(L.message050)
      ? 'green_space'
      : 'waste_collection';
  List<Map<String, dynamic>> regions() => repository
      .all('region')
      .where((e) => e.text('level') == 'urbanDistrict')
      .map((r) => prompt(r.title, '@region:${r.id}'))
      .toList();
  Future<Entity> _profileConsent(Entity c, String serviceId) => respond(
    c,
    L.message071,
    state: 'awaiting_profile_consent',
    intent: 'fill_form',
    values: {'serviceId': serviceId},
    cards: [
      prompt(L.message072, '@consent:yes'),
      prompt(L.message073, '@consent:no'),
    ],
  );
  Future<Entity> _track(Entity c, String id) async {
    final candidate = repository.caseById(id);
    if (candidate == null) {
      return respond(
        c,
        L.message074,
        state: 'unsupported_intent',
        intent: 'track_case',
      );
    }
    return respond(
      c,
      L.message075,
      state: 'tracking',
      intent: 'track_case',
      values: {'caseId': id},
      cards: [link('case', id, '/inbox/$id')],
    );
  }

  @override
  Future<Entity> handleTurn(String conversationId, String input) async {
    if (!repository.signedIn) {
      throw const DemoFailure('permissionDenied', L.message076);
    }
    await repository.checkRead('assistant');
    final c = repository.get('conversation', conversationId);
    if (c == null) throw const DemoFailure('permissionDenied', L.message077);
    final text = input.trim();
    if (text.isEmpty) return c;
    final display = text.startsWith('@') ? _commandLabel(text) : text;
    await repository.appendChat(c.id, sender: 'user', text: display);
    final q = normalizePersian(text);
    if (text == '@reject') return respond(c, L.message078, state: 'rejected');
    if (text.startsWith('@case:')) return _track(c, text.substring(6));
    if (text.startsWith('@service:')) {
      return _profileConsent(c, text.substring(9));
    }
    if (c.text('state') == 'awaiting_profile_consent') {
      if (!text.startsWith('@consent:')) {
        return respond(
          c,
          L.message079,
          state: 'awaiting_profile_consent',
          cards: [
            prompt(L.message072, '@consent:yes'),
            prompt(L.message080, '@consent:no'),
          ],
        );
      }
      final consent = text == '@consent:yes';
      return respond(
        c,
        consent ? L.message081 : L.message082,
        state: consent ? 'collecting_title' : 'collecting_region',
        values: {
          'profileConsent': consent,
          if (consent) 'regionId': repository.regionId,
        },
        cards: consent ? [prompt(L.message083, L.message083)] : regions(),
      );
    }
    if (text.startsWith('@region:')) {
      final region = text.substring(8);
      if (repository.get('region', region)?.text('level') != 'urbanDistrict') {
        return respond(c, L.message084, state: 'clarifying');
      }
      if (c.text('intent') == 'report_local_issue') {
        final draft = await repository.createDraft(
          serviceId: 'SRV-001',
          caseType: 'localIssue',
          values: {
            'title': L.message085(_categoryLabel(c.text('category'))),
            'description': c.text('description'),
            'location': c.text('location'),
            'category': c.text('category'),
            'regionId': region,
            'step': 4,
          },
        );
        final outcome = repository.routing(draft);
        return respond(
          c,
          L.message086(
            repository.name('authority', outcome.authorityId),
            outcome.explanation,
          ),
          state: 'awaiting_review',
          values: {'pendingDraftId': draft.id, 'regionId': region},
          cards: [
            link('draft', draft.id, '/assistant/drafts/${draft.id}'),
            prompt(L.message087, '@reject'),
          ],
        );
      }
      if (c.text('intent') == 'fill_form') {
        return respond(
          c,
          L.message081,
          state: 'collecting_title',
          values: {'regionId': region},
        );
      }
      return respond(
        c,
        L.message088,
        state: 'presenting_options',
        values: {'regionId': region},
        cards: repository
            .all('service')
            .where((e) => e.items('regionIds').contains(region))
            .take(5)
            .map((e) => link('service', e.id, '/services/${e.id}'))
            .toList(),
      );
    }
    if (c.text('intent') == 'fill_form' &&
        c.text('state') == 'collecting_title') {
      final error = _validate(c.text('serviceId', 'SRV-002'), 'title', text);
      if (error != null) return respond(c, error, state: 'collecting_title');
      return respond(
        c,
        L.message090,
        state: 'collecting_description',
        values: {'draftTitle': text},
      );
    }
    if (c.text('intent') == 'fill_form' &&
        c.text('state') == 'collecting_description') {
      final error = _validate(
        c.text('serviceId', 'SRV-002'),
        'description',
        text,
      );
      if (error != null) {
        return respond(c, error, state: 'collecting_description');
      }
      final d = await repository.createDraft(
        serviceId: c.text('serviceId', 'SRV-002'),
        caseType: 'assistedApplication',
        values: {
          'title': c.text('draftTitle'),
          'description': text,
          'regionId': c.text('regionId'),
          'profileConsent': c.flag('profileConsent'),
          'step': 3,
        },
      );
      return respond(
        c,
        L.message091,
        state: 'awaiting_review',
        values: {'pendingDraftId': d.id},
        cards: [
          link('draft', d.id, '/assistant/drafts/${d.id}'),
          prompt(L.message092, '@reject'),
        ],
      );
    }
    if (c.text('intent') == 'report_local_issue' &&
        c.text('state') == 'collecting_location') {
      if (normalizePersian(text).length < 5) {
        return respond(c, L.message093, state: 'collecting_location');
      }
      return respond(
        c,
        L.message094,
        state: 'collecting_region',
        values: {'location': text},
        cards: regions(),
      );
    }
    if (c.text('state') == 'collecting_region') {
      return respond(
        c,
        L.message095,
        state: 'collecting_region',
        cards: regions(),
      );
    }
    if (q.contains('case-demo-')) {
      final match = RegExp(r'case-demo-\d+').firstMatch(q);
      if (match != null) return _track(c, match.group(0)!.toUpperCase());
    }
    if (text == '@refresh' && c.text('caseId').isNotEmpty) {
      return _track(c, c.text('caseId'));
    }
    final intent = classify(text);
    if (intent == 'report_local_issue') {
      final category = _category(q);
      final description = normalizePersian(text).length >= 10
          ? text
          : L.message096(_categoryLabel(category));
      return respond(
        c,
        L.message097,
        state: 'collecting_location',
        intent: intent,
        values: {'description': description, 'category': category},
        cards: [prompt(L.message098, L.message099)],
      );
    }
    if (intent == 'track_case') {
      if (c.text('contextId').startsWith('CASE-')) {
        return _track(c, c.text('contextId'));
      }
      if (repository.myCases.length == 1) {
        return _track(c, repository.myCases.single.id);
      }
      if (repository.myCases.isEmpty) {
        return respond(
          c,
          L.message100,
          state: 'presenting_options',
          intent: intent,
          cards: [link('service', 'SRV-002', '/services/SRV-002')],
        );
      }
      return respond(
        c,
        L.message101,
        intent: intent,
        cards: repository.myCases
            .map((e) => prompt(e.title, '@case:${e.id}'))
            .toList(),
      );
    }
    if (intent == 'fill_form') {
      final contextService = repository.get('service', c.text('contextId'));
      if (contextService != null && contextService.text('target') == 'apply') {
        return _profileConsent(c, contextService.id);
      }
      return respond(
        c,
        L.message102,
        intent: intent,
        state: 'clarifying',
        cards: [
          for (final id in ['SRV-002', 'SRV-015'])
            prompt(repository.name('service', id), '@service:$id'),
        ],
      );
    }
    if (intent == 'discover_service') {
      final matches = repository
          .all('service')
          .where(
            (e) =>
                normalizePersian(e.title).contains(q) ||
                q.contains(normalizePersian(e.title)) ||
                (q.contains(normalizePersian('سمن')) && e.id == 'SRV-002'),
          )
          .toList();
      if (matches.isNotEmpty) {
        return respond(
          c,
          L.message103,
          intent: intent,
          cards: matches
              .map((e) => link('service', e.id, '/services/${e.id}'))
              .toList(),
        );
      }
      return respond(
        c,
        L.message104,
        state: 'clarifying',
        intent: intent,
        cards: [
          prompt(L.message083, L.message083),
          prompt(L.message105, L.message106),
          ...regions(),
        ],
      );
    }
    if (intent == 'book_appointment') {
      return respond(
        c,
        L.message107,
        intent: intent,
        cards: [
          {
            'kind': 'navigation',
            'title': L.message108,
            'route': '/appointments/new',
          },
        ],
      );
    }
    if (intent == 'find_center') {
      return respond(
        c,
        L.message109,
        intent: intent,
        cards: repository
            .local('center')
            .map((e) => link('center', e.id, '/area/centers/${e.id}'))
            .toList(),
      );
    }
    if (intent == 'explain_alert') {
      return respond(
        c,
        L.message110(displayDate(repository.clock.iso)),
        intent: intent,
        cards: [
          {'kind': 'navigation', 'title': L.message111, 'route': '/safety'},
          {
            'kind': 'navigation',
            'title': L.message112,
            'route': '/public/safety',
          },
        ],
      );
    }
    return respond(
      c,
      L.message113,
      state: 'unsupported_intent',
      intent: 'unsupported',
      cards: [
        prompt(L.message114, L.message114),
        prompt(L.message115, L.message115),
      ],
    );
  }

  String _categoryLabel(String category) =>
      const {
        'waste_collection': L.message116,
        'lighting': L.message117,
        'road': L.message118,
        'green_space': L.message050,
      }[category] ??
      L.message119;
  String _commandLabel(String command) {
    if (command.startsWith('@region:')) {
      return L.message120(repository.name('region', command.substring(8)));
    }
    if (command.startsWith('@service:')) {
      return L.message121(repository.name('service', command.substring(9)));
    }
    if (command.startsWith('@case:')) {
      return L.message122(fa(command.substring(6)));
    }
    return const {
          '@consent:yes': L.message123,
          '@consent:no': L.message124,
          '@reject': L.message125,
          '@refresh': L.message126,
        }[command] ??
        L.message127;
  }
}
