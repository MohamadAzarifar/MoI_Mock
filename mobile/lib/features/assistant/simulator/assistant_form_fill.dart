import '../../../core/localization/catalog.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/entities/entity.dart';
import '../../../domain/rules/rules.dart';
import '../../services/ngo/ngo_assets.dart';
import '../../services/ngo/ngo_models.dart';
import '../../services/ngo/ngo_rules.dart';
import '../../services/ngo/ngo_sample_values.dart';
import '../../services/ngo/ngo_steps.dart';
import 'local_assistant_engine.dart';

const _issueCategories = {
  'waste_collection': L.message046,
  'lighting': L.message117,
  'road': L.message118,
  'obstruction': L.message543,
  'green_space': L.message050,
  'other': L.message544,
};

/// Service-aware assisted filling: inspect the real flow, ask the approach,
/// then suggest values from that service's form.
class AssistantFormFill {
  AssistantFormFill(this.engine);
  final LocalAssistantEngine engine;
  DemoRepository get repository => engine.repository;

  Future<Entity> start(Entity c, String text) async {
    final service = resolveService(c, text);
    if (service == null) {
      return engine.respond(
        c,
        L.message863,
        intent: 'fill_form',
        state: 'clarifying',
        cards: [
          for (final item in _choosableServices())
            engine.prompt(item.title, '@service:${item.id}'),
        ],
      );
    }
    return begin(c, service);
  }

  Entity? resolveService(Entity c, String text) {
    if (text.startsWith('@service:')) {
      return repository.get('service', text.substring(9));
    }
    final fromContext = repository.get('service', c.text('contextId'));
    if (fromContext != null) return fromContext;
    final q = normalizePersian(text);
    if (q.isEmpty ||
        q == normalizePersian(L.message128) ||
        [
          L.message054,
          L.message055,
          L.message056,
          L.message057,
        ].any((token) => q == normalizePersian(token))) {
      return null;
    }
    final matches = repository
        .all('service')
        .where(
          (e) =>
              normalizePersian(e.title).contains(q) ||
              q.contains(normalizePersian(e.title)),
        )
        .toList();
    if (matches.length == 1) return matches.single;
    return null;
  }

  Future<Entity> begin(Entity c, Entity service) async {
    final kind = formKind(service);
    final steps = flowSteps(service, kind);
    if (kind.isEmpty) {
      return engine.respond(
        c,
        '${L.message852(service.title)}\n${L.message858(steps)}',
        intent: 'fill_form',
        state: 'presenting_options',
        values: {'serviceId': service.id, 'fillKind': ''},
        cards: [
          engine.link('service', service.id, '/services/${service.id}'),
          if (service.text('target').startsWith('/'))
            {
              'kind': 'navigation',
              'title': service.title,
              'route': service.text('target'),
            },
        ],
      );
    }
    return engine.respond(
      c,
      '${L.message852(service.title)}\n${L.message853(steps)}\n${L.message854}',
      intent: 'fill_form',
      state: 'awaiting_fill_approach',
      values: {
        'serviceId': service.id,
        'fillKind': kind,
        'profileConsent': false,
      },
      cards: [
        engine.prompt(L.message855, '@fill:suggest'),
        engine.prompt(L.message856, '@fill:ask'),
        engine.prompt(L.message857, '@fill:open'),
      ],
    );
  }

  Future<Entity> handle(Entity c, String text) async {
    final service =
        repository.get('service', c.text('serviceId')) ??
        resolveService(c, text);
    if (service == null) return start(c, text);
    if (c.text('serviceId').isEmpty) return begin(c, service);
    final kind = c.text('fillKind', formKind(service));
    final state = c.text('state');

    if (text == '@fill:open' ||
        (state == 'awaiting_fill_approach' && text == L.message857)) {
      return engine.respond(
        c,
        L.message852(service.title),
        state: 'presenting_options',
        cards: [
          {
            'kind': 'navigation',
            'title': L.message857,
            'route': applyRoute(service),
          },
        ],
      );
    }
    if (text == '@fill:suggest' ||
        (state == 'awaiting_fill_approach' && text == L.message855)) {
      return _showSuggestions(c, service, kind);
    }
    if (text == '@fill:ask' ||
        (state == 'awaiting_fill_approach' && text == L.message856)) {
      return _startAsking(c, service, kind);
    }
    if (state == 'awaiting_fill_approach') {
      return begin(c, service);
    }
    if (text == '@fill:accept' ||
        (state == 'awaiting_fill_suggestions' && text == L.message860)) {
      return _createSuggestedDraft(c, service, kind);
    }
    if (state == 'awaiting_fill_suggestions') {
      return _showSuggestions(c, service, kind);
    }
    if (kind == 'ngo') return _handleNgoAsk(c, service, text);
    return _handleSimpleAsk(c, service, kind, text);
  }

  bool handles(Entity c, String text) {
    if (text.startsWith('@fill:') ||
        text.startsWith('@suggest:') ||
        text.startsWith('@ngofield:') ||
        text.startsWith('@ngoopt:') ||
        text.startsWith('@category:')) {
      return true;
    }
    const states = {
      'clarifying',
      'awaiting_fill_approach',
      'awaiting_fill_suggestions',
      'collecting_title',
      'collecting_description',
      'collecting_location',
      'collecting_category',
      'collecting_ngo_field',
    };
    return c.text('intent') == 'fill_form' && states.contains(c.text('state'));
  }

  String formKind(Entity service) {
    if (service.id == 'SRV-002' || service.text('schemaId') == 'ngoRegister') {
      return 'ngo';
    }
    if (service.text('target') == 'apply') return 'application';
    if (service.text('target') == '/civic/reports/new') return 'issue';
    if (service.text('target') == '/civic/suggestions/new') return 'suggestion';
    return '';
  }

  String applyRoute(Entity service) {
    final target = service.text('target');
    if (target == 'apply') return '/services/${service.id}/apply';
    if (target.startsWith('/')) return target;
    return '/services/${service.id}';
  }

  String flowSteps(Entity service, String kind) {
    if (kind == 'ngo') {
      return ngoWizardSteps.map((s) => s.title).join(' ← ');
    }
    if (kind == 'issue') {
      return [
        L.message552,
        L.message553,
        L.message554,
        L.message257,
        L.message555,
      ].join(' ← ');
    }
    if (kind == 'application' || kind == 'suggestion') {
      return [
        L.message556,
        L.message557,
        L.message558,
        L.message559,
      ].join(' ← ');
    }
    return switch (service.text('target')) {
      '/appointments/new' => [
        L.message846,
        L.message847,
        L.message848,
        L.message849,
      ].join(' ← '),
      _ => service.items('requirements').map((e) => '$e').join(' ← '),
    };
  }

  Future<Entity> _showSuggestions(Entity c, Entity service, String kind) async {
    final suggestion = await suggestedValues(service, kind);
    return engine.respond(
      c,
      L.message859(await _formatSuggestion(service, kind, suggestion)),
      state: 'awaiting_fill_suggestions',
      values: {
        'serviceId': service.id,
        'fillKind': kind,
        'suggestedTitle': suggestion['title'] ?? '',
        'suggestedDescription': suggestion['description'] ?? '',
        'suggestedLocation': suggestion['location'] ?? '',
        'suggestedCategory': suggestion['category'] ?? '',
        if (suggestion['ngoValues'] != null)
          'ngoValues': suggestion['ngoValues'],
      },
      cards: [
        engine.prompt(L.message860, '@fill:accept'),
        engine.prompt(L.message856, '@fill:ask'),
      ],
    );
  }

  Future<Map<String, dynamic>> suggestedValues(
    Entity service,
    String kind,
  ) async {
    if (kind == 'ngo') {
      final assets = await NgoAssets.load();
      final ngo = buildNgoSampleValues(assets.lookups);
      return {
        'title': ngo['ngoName1'],
        'description': ngo['ngoObjective'],
        'ngoValues': ngo,
      };
    }
    final requirements = service
        .items('requirements')
        .map((e) => '$e')
        .where((e) => e.isNotEmpty)
        .join('، ');
    final description = requirements.length >= 10
        ? 'درخواست «${service.title}» با توجه به شرایط: $requirements'
        : 'شرح درخواست برای خدمت ${service.title}';
    return {
      'title': service.title,
      'description': description,
      if (kind == 'issue') 'location': L.message099,
      if (kind == 'issue') 'category': 'waste_collection',
      'regionId': repository.regionId,
    };
  }

  Future<Entity> _createSuggestedDraft(
    Entity c,
    Entity service,
    String kind,
  ) async {
    final suggestion = await suggestedValues(service, kind);
    return _saveDraft(c, service, kind, {
      ...suggestion,
      'profileConsent': true,
    });
  }

  Future<Entity> _startAsking(Entity c, Entity service, String kind) async {
    if (kind == 'ngo') {
      return _askNgoField(c, service, {});
    }
    final suggestion = await suggestedValues(service, kind);
    final values = {
      'serviceId': service.id,
      'fillKind': kind,
      'suggestedTitle': suggestion['title'],
      'suggestedDescription': suggestion['description'],
      'suggestedLocation': suggestion['location'] ?? '',
      'suggestedCategory': suggestion['category'] ?? '',
    };
    if (kind == 'issue') {
      return engine.respond(
        c,
        L.message864(L.message566),
        state: 'collecting_category',
        values: values,
        cards: [
          for (final entry in _issueCategories.entries)
            engine.prompt(entry.value, '@category:${entry.key}'),
        ],
      );
    }
    return engine.respond(
      c,
      L.message864(L.message081),
      state: 'collecting_title',
      values: values,
      cards: [
        engine.prompt(L.message861('${suggestion['title']}'), '@suggest:title'),
      ],
    );
  }

  Future<Entity> _handleSimpleAsk(
    Entity c,
    Entity service,
    String kind,
    String text,
  ) async {
    final state = c.text('state');
    if (state == 'collecting_category') {
      final category = text.startsWith('@category:')
          ? text.substring(10)
          : _issueCategories.entries
                .where((e) => e.value == text || e.key == text)
                .map((e) => e.key)
                .firstOrNull;
      if (category == null || !_issueCategories.containsKey(category)) {
        return engine.respond(
          c,
          L.message864(L.message566),
          state: 'collecting_category',
          cards: [
            for (final entry in _issueCategories.entries)
              engine.prompt(entry.value, '@category:${entry.key}'),
          ],
        );
      }
      return engine.respond(
        c,
        L.message864(L.message081),
        state: 'collecting_title',
        values: {'draftCategory': category},
        cards: [
          engine.prompt(
            L.message861(c.text('suggestedTitle')),
            '@suggest:title',
          ),
        ],
      );
    }
    if (state == 'collecting_title') {
      final title = text == '@suggest:title' ? c.text('suggestedTitle') : text;
      final error = _validateSimple(kind, 'title', title);
      if (error != null) {
        return engine.respond(
          c,
          error,
          state: 'collecting_title',
          cards: [
            engine.prompt(
              L.message861(c.text('suggestedTitle')),
              '@suggest:title',
            ),
          ],
        );
      }
      return engine.respond(
        c,
        L.message864(L.message090),
        state: 'collecting_description',
        values: {'draftTitle': title},
        cards: [
          engine.prompt(
            L.message861(c.text('suggestedDescription')),
            '@suggest:description',
          ),
        ],
      );
    }
    if (state == 'collecting_description') {
      final description = text == '@suggest:description'
          ? c.text('suggestedDescription')
          : text;
      final error = _validateSimple(kind, 'description', description);
      if (error != null) {
        return engine.respond(
          c,
          error,
          state: 'collecting_description',
          cards: [
            engine.prompt(
              L.message861(c.text('suggestedDescription')),
              '@suggest:description',
            ),
          ],
        );
      }
      if (kind == 'issue') {
        return engine.respond(
          c,
          L.message864(L.message094),
          state: 'collecting_location',
          values: {'draftDescription': description},
          cards: [
            engine.prompt(
              L.message861(c.text('suggestedLocation', L.message099)),
              '@suggest:location',
            ),
          ],
        );
      }
      return engine.respond(
        c,
        L.message071,
        state: 'awaiting_profile_consent',
        values: {'draftDescription': description},
        cards: [
          engine.prompt(L.message072, '@consent:yes'),
          engine.prompt(L.message073, '@consent:no'),
        ],
      );
    }
    if (state == 'collecting_location') {
      final location = text == '@suggest:location'
          ? c.text('suggestedLocation', L.message099)
          : text;
      if (normalizePersian(location).length < 5) {
        return engine.respond(c, L.message093, state: 'collecting_location');
      }
      return engine.respond(
        c,
        L.message071,
        state: 'awaiting_profile_consent',
        values: {'draftLocation': location},
        cards: [
          engine.prompt(L.message072, '@consent:yes'),
          engine.prompt(L.message073, '@consent:no'),
        ],
      );
    }
    return _startAsking(c, service, kind);
  }

  Future<Entity> finishSimpleDraft(Entity c, {required String regionId}) async {
    final service = repository.get('service', c.text('serviceId'))!;
    final kind = c.text('fillKind', formKind(service));
    return _saveDraft(c, service, kind, {
      'title': c.text('draftTitle'),
      'description': c.text('draftDescription'),
      'location': c.text('draftLocation'),
      'category': c.text('draftCategory', 'waste_collection'),
      'regionId': regionId,
      'profileConsent': c.flag('profileConsent'),
    });
  }

  Future<Entity> _handleNgoAsk(Entity c, Entity service, String text) async {
    final assets = await NgoAssets.load();
    final values = Map<String, dynamic>.from(c.object('ngoValues'));
    final field = _nextNgoField(assets, values);
    if (field == null) {
      return _saveDraft(c, service, 'ngo', {
        'title': values['ngoName1'],
        'description': values['ngoObjective'],
        'ngoValues': values,
      });
    }
    final sample = await _ngoSuggestion(assets, values, field);
    dynamic nextValue;
    if (text == '@ngofield:${field.bind}') {
      nextValue = sample;
    } else if (text.startsWith('@ngoopt:')) {
      nextValue = _parseNgoOption(field, text.substring(8), assets, values);
    } else {
      nextValue = _parseTypedNgo(field, text, assets, values, sample);
    }
    if (nextValue == null || !_hasNgoValue(nextValue)) {
      return _askNgoField(c, service, values);
    }
    values[field.bind] = nextValue;
    clearDependents(field.bind, assets.contract.fields, values);
    return _askNgoField(c, service, values);
  }

  Future<Entity> _askNgoField(
    Entity c,
    Entity service,
    Map<String, dynamic> values,
  ) async {
    final assets = await NgoAssets.load();
    final field = _nextNgoField(assets, values);
    if (field == null) {
      return _saveDraft(c, service, 'ngo', {
        'title': values['ngoName1'],
        'description': values['ngoObjective'],
        'ngoValues': values,
      });
    }
    final sample = await _ngoSuggestion(assets, values, field);
    final suggested = _displayNgoValue(field, sample, assets);
    final options = resolveOptions(
      field: field,
      lookups: assets.lookups,
      flags: assets.contract.flags,
      values: values,
    );
    final listField = field.widget == 'checkbox-group';
    return engine.respond(
      c,
      options.isEmpty || listField
          ? L.message864(_ngoLabel(field))
          : L.message865,
      state: 'collecting_ngo_field',
      values: {'serviceId': service.id, 'fillKind': 'ngo', 'ngoValues': values},
      cards: [
        if (suggested.isNotEmpty)
          engine.prompt(L.message861(suggested), '@ngofield:${field.bind}'),
        if (!listField)
          for (final option in options.take(8))
            engine.prompt(option.label, '@ngoopt:${option.value}'),
      ],
    );
  }

  Future<Entity> _saveDraft(
    Entity c,
    Entity service,
    String kind,
    Map<String, dynamic> values,
  ) async {
    late final Entity draft;
    if (kind == 'ngo') {
      final ngo = Map<String, dynamic>.from(
        (values['ngoValues'] as Map?) ?? values,
      );
      draft = await repository.createDraft(
        serviceId: service.id,
        caseType: 'ngoRegister',
        values: {
          'ngoValues': ngo,
          'ngoStep': ngoWizardSteps.length - 2,
          'title': '${values['title'] ?? ngo['ngoName1']}',
          'description': '${values['description'] ?? ngo['ngoObjective']}',
        },
      );
    } else {
      draft = await repository.createDraft(
        serviceId: service.id,
        caseType: kind == 'issue'
            ? 'localIssue'
            : kind == 'suggestion'
            ? 'suggestion'
            : 'assistedApplication',
        values: {
          'title': values['title'],
          'description': values['description'],
          if (kind == 'issue') 'location': values['location'] ?? L.message099,
          if (kind == 'issue')
            'category': values['category'] ?? 'waste_collection',
          'regionId': values['regionId'] ?? repository.regionId,
          'profileConsent': values['profileConsent'] ?? true,
          'step': kind == 'issue' ? 4 : 3,
        },
      );
    }
    return engine.respond(
      c,
      L.message862,
      state: 'awaiting_review',
      values: {'pendingDraftId': draft.id, 'serviceId': service.id},
      cards: [
        engine.link('draft', draft.id, '/assistant/drafts/${draft.id}'),
        engine.prompt(L.message092, '@reject'),
      ],
    );
  }

  String? _validateSimple(String kind, String fieldId, String value) {
    final schemaId = switch (kind) {
      'issue' => 'issue',
      'suggestion' => 'suggestion',
      _ => 'application',
    };
    final schema = repository.get('schema', schemaId);
    if (schema == null) return null;
    final definition = Map<String, dynamic>.from(
      schema.items('fields').firstWhere((e) => (e as Map)['id'] == fieldId)
          as Map,
    );
    return validateField(Entity('field', fieldId, definition), value);
  }

  List<Entity> _choosableServices() {
    final items =
        repository.all('service').where((e) => formKind(e).isNotEmpty).toList()
          ..sort(
            (a, b) => b.number('popularity').compareTo(a.number('popularity')),
          );
    return items.take(12).toList();
  }

  List<NgoField> _ngoAskFields(NgoAssets assets, Map<String, dynamic> values) {
    final byBind = {
      for (final field in assets.contract.fields) field.bind: field,
    };
    return [
      for (final step in ngoWizardSteps)
        if (step.kind == NgoStepKind.fields)
          for (final bind in step.binds)
            if (byBind[bind] != null &&
                isVisible(byBind[bind]!, assets.contract.flags, values) &&
                isEditable(byBind[bind]!, assets.contract.flags, values))
              byBind[bind]!,
    ];
  }

  NgoField? _nextNgoField(NgoAssets assets, Map<String, dynamic> values) {
    for (final field in _ngoAskFields(assets, values)) {
      if (!_hasNgoValue(values[field.bind])) return field;
    }
    return null;
  }

  bool _hasNgoValue(dynamic value) {
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    if (value is List) return value.isNotEmpty;
    return true;
  }

  Future<dynamic> _ngoSuggestion(
    NgoAssets assets,
    Map<String, dynamic> values,
    NgoField field,
  ) async {
    final sample = Map<String, dynamic>.from(
      (await suggestedValues(
            repository.get('service', 'SRV-002')!,
            'ngo',
          ))['ngoValues']
          as Map,
    );
    final options = resolveOptions(
      field: field,
      lookups: assets.lookups,
      flags: assets.contract.flags,
      values: {...sample, ...values},
    );
    final sampleValue = sample[field.bind];
    if (options.isEmpty) return sampleValue;
    if (field.widget == 'checkbox-group') {
      if (sampleValue is List && sampleValue.isNotEmpty) return sampleValue;
      return [
        for (final option in options.take(2))
          option.ref?.toJson() ?? option.value,
      ];
    }
    if (_optionMatches(options, sampleValue)) return sampleValue;
    final first = options.first;
    return first.ref?.toJson() ?? first.value;
  }

  bool _optionMatches(List<NgoOption> options, dynamic value) {
    if (value == null) return false;
    if (value is Map) {
      final ref = NgoCodeRef.fromJson(Map<String, dynamic>.from(value));
      return options.any((o) => o.ref == ref);
    }
    return options.any((o) => o.value == '$value');
  }

  String _ngoLabel(NgoField field) {
    final label = field.label?.trim() ?? '';
    return label.isEmpty ? fallbackLabel(field.bind) : label;
  }

  Future<String> _formatSuggestion(
    Entity service,
    String kind,
    Map<String, dynamic> suggestion,
  ) async {
    if (kind == 'ngo') {
      final assets = await NgoAssets.load();
      final ngo = Map<String, dynamic>.from(suggestion['ngoValues'] as Map);
      return [
        for (final field in _ngoAskFields(assets, ngo))
          if (_hasNgoValue(ngo[field.bind]))
            L.message866(
              _ngoLabel(field),
              _displayNgoValue(field, ngo[field.bind], assets),
            ),
      ].join('\n');
    }
    final schemaId = switch (kind) {
      'issue' => 'issue',
      'suggestion' => 'suggestion',
      _ => 'application',
    };
    final schema = repository.get('schema', schemaId);
    final lines = <String>[];
    if (kind == 'issue') {
      lines.add(
        L.message866(
          L.message566,
          _issueCategories[suggestion['category']] ??
              '${suggestion['category']}',
        ),
      );
    }
    for (final item in schema?.items('fields') ?? const []) {
      final field = Map<String, dynamic>.from(item as Map);
      final id = field['id'] as String;
      lines.add(L.message866('${field['label']}', '${suggestion[id] ?? ''}'));
    }
    lines.add(
      L.message866(
        L.message546.replaceAll(' *', ''),
        repository.name(
          'region',
          '${suggestion['regionId'] ?? repository.regionId}',
        ),
      ),
    );
    return lines.join('\n');
  }

  String _displayNgoValue(NgoField field, dynamic value, NgoAssets assets) {
    if (value == null) return '';
    if (value is Map) {
      final code = '${value['code'] ?? ''}';
      final group = '${value['group'] ?? ''}';
      final match = assets.lookups.categories.where(
        (c) => c.group == group && c.code == code,
      );
      return match.isEmpty ? code : match.first.title;
    }
    if (value is List) {
      return value
          .map((item) => _displayNgoValue(field, item, assets))
          .where((e) => e.isNotEmpty)
          .join('، ');
    }
    if (field.bind.startsWith('activity') && field.bind != 'activityAxis') {
      final geo = assets.lookups.geo.where((g) => g.code == '$value');
      if (geo.isNotEmpty) return geo.first.name;
    }
    return '$value';
  }

  dynamic _parseNgoOption(
    NgoField field,
    String raw,
    NgoAssets assets,
    Map<String, dynamic> values,
  ) {
    final options = resolveOptions(
      field: field,
      lookups: assets.lookups,
      flags: assets.contract.flags,
      values: values,
    );
    for (final option in options) {
      if (option.value == raw) {
        final parsed = option.ref?.toJson() ?? option.value;
        if (field.widget == 'checkbox-group') return [parsed];
        return parsed;
      }
    }
    return raw;
  }

  dynamic _parseTypedNgo(
    NgoField field,
    String text,
    NgoAssets assets,
    Map<String, dynamic> values,
    dynamic sample,
  ) {
    final options = resolveOptions(
      field: field,
      lookups: assets.lookups,
      flags: assets.contract.flags,
      values: values,
    );
    if (options.isNotEmpty) {
      final q = normalizePersian(text);
      for (final option in options) {
        if (normalizePersian(option.label) == q || option.value == text) {
          final parsed = option.ref?.toJson() ?? option.value;
          if (field.widget == 'checkbox-group') return [parsed];
          return parsed;
        }
      }
      return null;
    }
    if (sample is num) {
      return int.tryParse(normalizePersian(text)) ??
          num.tryParse(normalizePersian(text));
    }
    final clean = text.trim();
    return clean.isEmpty ? null : clean;
  }
}
