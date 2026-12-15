part of 'demo_repository.dart';

extension CaseOperations on DemoRepository {
  Future<Entity> _createDraft(
    String serviceId,
    String caseType,
    Map<String, dynamic> values,
  ) => _write('DraftCreated', (tx) {
    tx.required('service', serviceId);
    final schema = switch (caseType) {
      'localIssue' => 'issue',
      'suggestion' => 'suggestion',
      'incidentDemo' => 'incident',
      'ngoRegister' => 'ngoRegister',
      _ => 'application',
    };
    final d = tx.make('draft', 'DRF', {
      'serviceId': serviceId,
      'caseType': caseType,
      'schemaId': schema,
      'regionId': tx.required('profile', tx.user).regionId,
      'title': '',
      'description': '',
      'location': '',
      'category': 'waste_collection',
      'attachments': <String>[],
      'step': 0,
      if (caseType == 'ngoRegister') 'ngoValues': <String, dynamic>{},
      if (caseType == 'ngoRegister') 'ngoStep': 0,
      if (caseType == 'ngoRegister') 'trackNumber': '',
      ...values,
      'status': 'draft',
    });
    final result = d.copy({'idempotencyKey': d.id});
    tx.put(result);
    return result;
  }, fault: 'draft');
  Future<void> _saveDraft(String id, Map<String, dynamic> values) =>
      _write('DraftSaved', (tx) {
        final draft = tx.owned('draft', id);
        if (draft.status != 'draft') {
          throw const DemoFailure('conflict', L.message636);
        }
        const allowed = {
          'title',
          'description',
          'location',
          'category',
          'regionId',
          'attachments',
          'step',
          'mapX',
          'mapY',
          'profileConsent',
          'ngoValues',
          'ngoStep',
          'trackNumber',
        };
        tx.put(
          draft.copy({
            ...Map.fromEntries(
              values.entries.where((e) => allowed.contains(e.key)),
            ),
            'updatedAt': tx.now,
          }),
        );
      }, fault: 'draft');
  Future<void> discardDraft(String id, {required bool confirmed}) =>
      _write('DraftDiscarded', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message637);
        final d = tx.owned('draft', id);
        if (d.status == 'submitted') {
          throw const DemoFailure('conflict', L.message638);
        }
        tx.put(d.copy({'status': 'cancelled', 'updatedAt': tx.now}));
      });
  Map<String, String> draftErrors(Entity draft) {
    if (draft.text('caseType') == 'ngoRegister') {
      final values = Map<String, dynamic>.from(draft.object('ngoValues'));
      if ((values['ngoName1']?.toString().trim() ?? '').length < 3) {
        return {'ngoName1': L.message768};
      }
      if ((values['ngoObjective']?.toString().trim() ?? '').length < 10 &&
          (values['ngoReason']?.toString().trim() ?? '').length < 10) {
        return {'ngoReason': L.message768};
      }
      return {};
    }
    final schema = get('schema', draft.text('schemaId'));
    final errors = <String, String>{};
    for (final item in schema?.items('fields') ?? []) {
      final data = Map<String, dynamic>.from(item as Map);
      final field = Entity('field', data['id'] as String, data);
      final error = validateField(field, draft.text(field.id));
      if (error != null) errors[field.id] = error;
    }
    if (get('region', draft.regionId)?.text('level') != 'urbanDistrict') {
      errors['regionId'] = L.message639;
    }
    return errors;
  }

  RoutingOutcome routing(Entity draft) =>
      routeIssue(all('rule'), draft.text('category'), draft.regionId);
  Future<Entity> _submitDraft(
    String id,
    bool confirmed,
    bool incidentConfirmed,
  ) => _write('DraftSubmitted', (tx) {
    final d = tx.owned('draft', id);
    if (!confirmed ||
        d.text('caseType') == 'incidentDemo' && !incidentConfirmed) {
      throw const DemoFailure('confirmation', L.message640);
    }
    if (d.status == 'submitted') return tx.owned('case', d.text('caseId'));
    if (d.status != 'draft') throw const DemoFailure('conflict', L.message641);
    if (draftErrors(d).isNotEmpty) {
      throw const DemoFailure('validation', L.message642);
    }
    final service = tx.required('service', d.text('serviceId'));
    final isIssue = d.text('caseType') == 'localIssue';
    final isNgo = d.text('caseType') == 'ngoRegister';
    if (isNgo && service.number('fee') > 0) {
      final paid = tx
          .list('payment')
          .any(
            (p) =>
                p.ownerId == tx.user &&
                p.text('draftId') == id &&
                p.status == 'success',
          );
      if (!paid) throw const DemoFailure('validation', L.message760);
    }
    final authority = isIssue
        ? routeIssue(
            tx.list('rule'),
            d.text('category'),
            d.regionId,
          ).authorityId
        : service.text('authorityId');
    var c = tx.make('case', 'CASE', {
      'title': d.title,
      'description': d.text('description'),
      'location': d.text('location'),
      'category': d.text('category'),
      'ownerId': tx.user,
      'regionId': d.regionId,
      'authorityId': authority,
      'status': 'submitted',
      'caseType': d.text('caseType'),
      'serviceId': service.id,
      'draftId': d.id,
      'attachments': d.items('attachments'),
      'fee': service.number('fee'),
      'actionDescription': '',
      if (isNgo) 'ngoValues': d.object('ngoValues'),
    });
    if (isNgo) {
      final digits = RegExp(r'\d+')
          .allMatches(c.id)
          .map((m) => m.group(0)!)
          .join();
      final track =
          d.text('trackNumber').isNotEmpty
              ? d.text('trackNumber')
              : '0021${digits.padLeft(6, '0')}';
      c = c.copy({'trackNumber': track});
      tx.put(c);
    }
    var result = c;
    if (isIssue) {
      final issue = tx.make('issue', 'ISS', {
        'caseId': c.id,
        'category': d.text('category'),
        'description': d.text('description'),
        'regionId': d.regionId,
        'location': d.text('location'),
        'mapX': d.decimal('mapX', .5),
        'mapY': d.decimal('mapY', .5),
        'authorityId': authority,
        'attachments': d.items('attachments'),
      });
      result = c.copy({'issueId': issue.id});
      tx.put(result);
    }
    if (d.text('caseType') == 'suggestion') {
      tx.make('suggestion', 'SUG', {
        'caseId': c.id,
        'title': c.title,
        'description': d.text('description'),
        'regionId': d.regionId,
      });
    }
    tx.event(
      result,
      isIssue ? 'IssueSubmitted' : 'CaseSubmitted',
      L.message643,
    );
    tx.notify(L.message644, c.title, '/inbox/${c.id}');
    tx.put(
      d.copy({
        'status': 'submitted',
        'caseId': c.id,
        'confirmedAt': tx.now,
        'updatedAt': tx.now,
        if (isNgo) 'trackNumber': result.text('trackNumber'),
      }),
    );
    for (final p
        in tx
            .list('payment')
            .where(
              (p) =>
                  p.ownerId == tx.user &&
                  p.text('draftId') == id &&
                  p.status == 'success',
            )) {
      tx.put(p.copy({'caseId': c.id}));
      tx.event(result, 'DemoPaymentSucceeded', L.message645);
    }
    for (final conversation
        in tx
            .list('conversation')
            .where(
              (e) => e.ownerId == tx.user && e.text('pendingDraftId') == id,
            )) {
      tx.put(
        conversation.copy({
          'state': 'completed',
          'caseId': c.id,
          'updatedAt': tx.now,
        }),
      );
      tx.make('message', 'MSG', {
        'conversationId': conversation.id,
        'sender': 'assistant',
        'text': L.message646,
        'cards': [
          {'kind': 'case', 'id': c.id, 'route': '/inbox/${c.id}'},
        ],
      });
    }
    return result;
  }, fault: 'case');
  Future<void> _transition(String id, String next, String explanation) =>
      _write('CaseTransition', (tx) {
        final c = tx.owned('case', id);
        validateTransition(c.status, next, explanation: explanation);
        final updated = c.copy({
          'status': next,
          'updatedAt': tx.now,
          'actionDescription': next == 'actionRequired' ? L.message647 : '',
        });
        tx.put(updated);
        tx.event(
          updated,
          'CaseStatusChanged',
          explanation.isEmpty ? L.message648 : explanation,
          from: c.status,
        );
        tx.notify(L.message649, c.title, '/inbox/$id');
      }, fault: 'case');
  Future<void> provideInformation(String id, String information) =>
      _write('CaseInformationProvided', (tx) {
        final c = tx.owned('case', id);
        if (c.status != 'actionRequired') {
          throw const DemoFailure('conflict', L.message650);
        }
        if (normalizePersian(information).length < 10 ||
            information.length > 1000) {
          throw const DemoFailure('validation', L.message651);
        }
        validateTransition(c.status, 'underReview');
        final updated = c.copy({
          'status': 'underReview',
          'actionDescription': '',
          'supplement': information,
          'updatedAt': tx.now,
        });
        tx.put(updated);
        tx.event(
          updated,
          'CaseInformationProvided',
          L.message652,
          from: c.status,
        );
        tx.notify(L.message653, c.title, '/inbox/$id');
      }, fault: 'case');
  Future<void> rateCase(String id, int rating, String comment) =>
      _write('CaseFeedback', (tx) {
        final c = tx.owned('case', id);
        if (!['resolved', 'closed'].contains(c.status) ||
            rating < 1 ||
            rating > 5) {
          throw const DemoFailure('validation', L.message654);
        }
        final feedbackId = '$id-${tx.user}';
        tx.put(
          Entity('feedback', feedbackId, {
            'ownerId': tx.user,
            'caseId': id,
            'rating': rating,
            'comment': comment,
            'createdAt': tx.now,
            'updatedAt': tx.now,
          }),
        );
      });
  Future<void> addSampleAttachment(String draftId) =>
      _write('AttachmentAdded', (tx) {
        final d = tx.owned('draft', draftId);
        if (d.status != 'draft') {
          throw const DemoFailure('conflict', L.message655);
        }
        if (d.items('attachments').isNotEmpty) return;
        final attachment = tx.make('attachment', 'ATT', {
          'title': L.message656,
          'assetPath': 'assets/illustrations/neighborhood.png',
          'kind': 'sample',
          'sizeBytes': 0,
        });
        tx.put(
          d.copy({
            'attachments': [attachment.id],
            'updatedAt': tx.now,
          }),
        );
      });
}
