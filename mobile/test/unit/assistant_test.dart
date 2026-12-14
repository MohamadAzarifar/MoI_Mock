import 'package:flutter_test/flutter_test.dart';
import 'package:moi/data/demo_repository.dart';
import 'package:moi/features/assistant/simulator/local_assistant_engine.dart';
import 'package:moi/domain/rules/rules.dart';
import 'repository_test.dart' as fixtures;

void main() {
  late DemoRepository repo;
  late LocalAssistantEngine engine;
  setUp(() async {
    repo = await fixtures.createRepository();
    engine = LocalAssistantEngine(repo);
  });
  tearDown(() async {
    await repo.close();
  });
  test(
    'AJ-01 discovers existing service and clarifies ambiguous requests',
    () async {
      final c = await engine.startConversation();
      expect(
        engine.classify(
          'برای پیگیری درخواست مربوط به محل سکونتم باید چه کار کنم؟',
        ),
        'discover_service',
      );
      var result = await engine.handleTurn(c.id, 'کشف خدمت');
      expect(result.text('state'), 'clarifying');
      result = await engine.handleTurn(c.id, 'صدور مجوز پروانه تأسیس سمن ملی و استانی');
      expect(result.text('intent'), 'discover_service');
      final message = repo.all('message').last;
      expect((message.items('cards').first as Map)['id'], 'SRV-002');
    },
  );
  test(
    'AJ-02 respects refusal and uses shared validation before creating draft',
    () async {
      final c = await engine.startConversation(contextId: 'SRV-002');
      await engine.handleTurn(c.id, 'فرم را تکمیل کن');
      await engine.handleTurn(c.id, '@consent:no');
      expect(repo.get('conversation', c.id)!.flag('profileConsent'), false);
      await engine.handleTurn(c.id, '@region:TEH-CITY-D02');
      await engine.handleTurn(c.id, 'عنوان درخواست نمونه');
      final invalid = await engine.handleTurn(c.id, 'کوتاه');
      expect(invalid.text('state'), 'collecting_description');
      final result = await engine.handleTurn(
        c.id,
        'درخواست اطلاعات نمونه درباره خدمات محله دارم.',
      );
      final d = repo.get('draft', result.text('pendingDraftId'))!;
      expect(d.regionId, 'TEH-CITY-D02');
      expect(d.flag('profileConsent'), false);
      expect(repo.draftErrors(d), isEmpty);
      expect(d.status, 'draft');
    },
  );
  test(
    'AJ-03 reads latest authorized case and never guesses among several',
    () async {
      final c = await engine.startConversation();
      await engine.handleTurn(c.id, 'درخواست من در چه وضعیتی است؟');
      expect(
        repo.all('message').last.items('cards').length,
        repo.myCases.length,
      );
      await engine.handleTurn(c.id, '@case:CASE-DEMO-000218');
      await repo.transitionCase('CASE-DEMO-000218', 'underReview');
      await engine.handleTurn(c.id, '@refresh');
      final card = repo.all('message').last.items('cards').first as Map;
      expect(repo.caseById(card['id'] as String)!.status, 'underReview');
      await repo.login('USR-DEMO-002');
      final other = await engine.startConversation();
      await engine.handleTurn(other.id, 'CASE-DEMO-000218');
      expect(repo.all('message').last.text('text'), contains('متعلق'));
    },
  );
  test(
    'AJ-04 builds proposal, explicit submission creates one consistent case',
    () async {
      final count = repo.myCases.length;
      final c = await engine.startConversation();
      var result = await engine.handleTurn(
        c.id,
        'در خیابان ما چند روز است زباله‌ها جمع‌آوری نشده؛ باید به کجا اطلاع بدهم؟',
      );
      expect(result.text('state'), 'collecting_location');
      await engine.handleTurn(c.id, 'خیابان فاطمی نزدیک تقاطع کارگر');
      result = await engine.handleTurn(c.id, '@region:TEH-CITY-D06');
      final d = repo.get('draft', result.text('pendingDraftId'))!;
      expect(repo.routing(d).authorityId, 'AUTH-TEH-MUN-D06');
      expect(repo.myCases.length, count);
      await expectLater(
        repo.submitDraft(d.id, confirmed: false),
        throwsA(isA<DemoFailure>()),
      );
      final submitted = await repo.submitDraft(d.id, confirmed: true);
      expect(repo.myCases.length, count + 1);
      expect(repo.get('conversation', c.id)!.text('caseId'), submitted.id);
      expect(repo.get('conversation', c.id)!.text('state'), 'completed');
      await repo.transitionCase(submitted.id, 'underReview');
      await engine.handleTurn(c.id, '@refresh');
      final card = repo.all('message').last.items('cards').first as Map;
      expect(card['id'], submitted.id);
      expect(repo.caseById(submitted.id)!.status, 'underReview');
    },
  );
  test('reject and unsupported text never submit a case', () async {
    final before = repo.myCases.length;
    final c = await engine.startConversation();
    await engine.handleTurn(c.id, 'گزارش مشکل پسماند');
    await engine.handleTurn(c.id, 'خیابان نمونه فاطمی');
    await engine.handleTurn(c.id, '@region:TEH-CITY-D06');
    await engine.handleTurn(c.id, '@reject');
    expect(repo.myCases.length, before);
    expect(repo.get('conversation', c.id)!.text('state'), 'rejected');
    final unknown = await engine.handleTurn(c.id, 'این متن خارج از موضوع است');
    expect(unknown.text('state'), 'unsupported_intent');
    expect(repo.myCases.length, before);
  });
  test('assistant needs local authenticated owner', () async {
    final c = await engine.startConversation();
    await repo.logout();
    await expectLater(
      engine.handleTurn(c.id, 'پیگیری پرونده'),
      throwsA(isA<DemoFailure>()),
    );
  });
}
