part of 'demo_repository.dart';

extension EngagementOperations on DemoRepository {
  Future<void> vote(String pollId, int option, {required bool confirmed}) =>
      _write('PollVoteCast', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message668);
        final poll = tx.required('poll', pollId);
        if (clock.expired(poll.text('endsAt')) ||
            clock.now.isBefore(poll.date('startsAt'))) {
          throw const DemoFailure('conflict', L.message669);
        }
        if (option < 0 || option >= poll.items('options').length) {
          throw const DemoFailure('validation', L.message670);
        }
        if (tx
            .list('vote')
            .any((v) => v.ownerId == tx.user && v.text('pollId') == pollId)) {
          throw const DemoFailure('conflict', L.message671);
        }
        tx.make('vote', 'VOTE', {'pollId': pollId, 'option': option});
      }, fault: 'poll');
  List<int> pollResults(String pollId) {
    final poll = get('poll', pollId);
    if (poll == null) return [];
    final totals = poll.items('counts').cast<int>().toList();
    // Only aggregate counts cross the ownership boundary; identities never do.
    for (final vote in _state.values.where(
      (e) => e.kind == 'vote' && e.text('pollId') == pollId,
    )) {
      totals[vote.number('option')]++;
    }
    return totals;
  }

  Future<void> enroll(
    String campaignId, {
    required bool confirmed,
    bool cancel = false,
  }) => _write(cancel ? 'VolunteerCancelled' : 'VolunteerEnrollmentCreated', (
    tx,
  ) {
    if (!confirmed) throw const DemoFailure('confirmation', L.message672);
    final campaign = tx.required('campaign', campaignId);
    final prior = tx
        .list('enrollment')
        .where(
          (e) => e.ownerId == tx.user && e.text('campaignId') == campaignId,
        )
        .firstOrNull;
    if (cancel) {
      if (prior == null || prior.status == 'cancelled') return;
      tx.put(prior.copy({'status': 'cancelled', 'updatedAt': tx.now}));
      tx.put(
        campaign.copy({
          'registered': campaign.number('registered') - 1,
          'status': 'active',
        }),
      );
      return;
    }
    if (prior != null && prior.status != 'cancelled') return;
    if (campaign.number('registered') >= campaign.number('capacity')) {
      throw const DemoFailure('conflict', L.message673);
    }
    final count = campaign.number('registered') + 1;
    tx.put(
      campaign.copy({
        'registered': count,
        'status': count == campaign.number('capacity') ? 'full' : 'active',
      }),
    );
    if (prior == null) {
      tx.make('enrollment', 'ENR', {
        'campaignId': campaignId,
        'status': 'confirmed',
      });
    } else {
      tx.put(prior.copy({'status': 'confirmed', 'updatedAt': tx.now}));
    }
  }, fault: 'campaign');
  Future<Entity> createConversation({
    String contextRoute = '',
    String contextId = '',
  }) => _write('ConversationStarted', (tx) {
    final c = tx.make('conversation', 'CHAT', {
      'title': L.message674,
      'contextRoute': contextRoute,
      'contextId': contextId,
      'state': 'idle',
      'intent': '',
      'pendingDraftId': '',
    });
    tx.make('message', 'MSG', {
      'conversationId': c.id,
      'sender': 'assistant',
      'text': L.message675,
      'cards': [],
    });
    return c;
  });
  Future<void> appendChat(
    String conversationId, {
    required String sender,
    required String text,
    List<Map<String, dynamic>> cards = const [],
    Map<String, dynamic> session = const {},
  }) => _write('AssistantTurn', (tx) {
    final c = tx.owned('conversation', conversationId);
    tx.make('message', 'MSG', {
      'conversationId': conversationId,
      'sender': sender,
      'text': text,
      'cards': cards,
    });
    tx.put(
      c.copy({
        ...session,
        'updatedAt': tx.now,
        if (sender == 'user' && c.title == L.message674)
          'title': text.length > 45 ? text.substring(0, 45) : text,
      }),
    );
  }, fault: 'assistant');
}
