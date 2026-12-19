import 'package:flutter_test/flutter_test.dart';
import 'package:moi/data/demo_repository.dart';
import 'package:moi/features/assistant/simulator/local_assistant_engine.dart';
import 'package:moi/domain/rules/rules.dart';
import 'repository_test.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
      result = await engine.handleTurn(
        c.id,
        'صدور مجوز پروانه تأسیس سمن ملی و استانی',
      );
      expect(result.text('intent'), 'discover_service');
      final message = repo.all('message').last;
      expect((message.items('cards').first as Map)['id'], 'SRV-002');
    },
  );
  test(
    'AJ-02 respects refusal and uses shared validation before creating draft',
    () async {
      final c = await engine.startConversation(contextId: 'SRV-015');
      var result = await engine.handleTurn(c.id, 'فرم را تکمیل کن');
      expect(result.text('state'), 'awaiting_fill_approach');
      expect(result.text('serviceId'), 'SRV-015');
      await engine.handleTurn(c.id, '@fill:ask');
      await engine.handleTurn(c.id, 'عنوان درخواست');
      final invalid = await engine.handleTurn(c.id, 'کوتاه');
      expect(invalid.text('state'), 'collecting_description');
      await engine.handleTurn(c.id, 'درخواست اطلاعات درباره خدمات محله دارم.');
      await engine.handleTurn(c.id, '@consent:no');
      expect(repo.get('conversation', c.id)!.flag('profileConsent'), false);
      result = await engine.handleTurn(c.id, '@region:TEH-CITY-D02');
      final d = repo.get('draft', result.text('pendingDraftId'))!;
      expect(d.regionId, 'TEH-CITY-D02');
      expect(d.flag('profileConsent'), false);
      expect(d.text('caseType'), 'assistedApplication');
      expect(repo.draftErrors(d), isEmpty);
      expect(d.status, 'draft');
    },
  );
  test(
    'SRV-002 fill uses the NGO wizard and can apply suggested sample values',
    () async {
      final c = await engine.startConversation(contextId: 'SRV-002');
      var result = await engine.handleTurn(c.id, 'فرم را تکمیل کن');
      expect(result.text('state'), 'awaiting_fill_approach');
      expect(result.text('fillKind'), 'ngo');
      result = await engine.handleTurn(c.id, '@fill:suggest');
      expect(result.text('state'), 'awaiting_fill_suggestions');
      result = await engine.handleTurn(c.id, '@fill:accept');
      final d = repo.get('draft', result.text('pendingDraftId'))!;
      expect(d.text('caseType'), 'ngoRegister');
      expect(d.text('serviceId'), 'SRV-002');
      expect(d.object('ngoValues')['ngoName1'], isNotEmpty);
      expect(repo.draftErrors(d), isEmpty);
    },
  );
  test(
    'non-form services explain the real path instead of a default form',
    () async {
      final c = await engine.startConversation(contextId: 'SRV-003');
      final result = await engine.handleTurn(c.id, 'فرم را تکمیل کن');
      expect(result.text('serviceId'), 'SRV-003');
      expect(result.text('fillKind'), '');
      expect(
        repo.all('message').last.text('text'),
        contains('فرم درخواست ندارد'),
      );
    },
  );
  test('issue fill follows the civic report form', () async {
    final c = await engine.startConversation(contextId: 'SRV-001');
    var result = await engine.handleTurn(c.id, 'فرم را تکمیل کن');
    expect(result.text('fillKind'), 'issue');
    result = await engine.handleTurn(c.id, '@fill:suggest');
    result = await engine.handleTurn(c.id, '@fill:accept');
    final d = repo.get('draft', result.text('pendingDraftId'))!;
    expect(d.text('caseType'), 'localIssue');
    expect(d.text('location'), isNotEmpty);
    expect(repo.draftErrors(d), isEmpty);
  });
  test('fill form without a service asks which service to use', () async {
    final c = await engine.startConversation();
    final result = await engine.handleTurn(c.id, 'فرم را تکمیل کن');
    expect(result.text('state'), 'clarifying');
    expect(repo.all('message').last.items('cards'), isNotEmpty);
  });
  test('NGO ask path starts with the first real wizard field', () async {
    final c = await engine.startConversation(contextId: 'SRV-002');
    await engine.handleTurn(c.id, 'فرم را تکمیل کن');
    final result = await engine.handleTurn(c.id, '@fill:ask');
    expect(result.text('state'), 'collecting_ngo_field');
    final accepted = await engine.handleTurn(c.id, '@ngofield:organization');
    expect(accepted.object('ngoValues')['organization'], isNotNull);
  });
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
    await engine.handleTurn(c.id, 'خیابان فاطمی');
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
