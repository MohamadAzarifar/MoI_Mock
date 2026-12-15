import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers.dart';

void main() {
  testWidgets(
    'critical controls have semantic labels and suitable tap targets',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final repo = await mountApp(tester);
      try {
        expect(find.byTooltip('اعلان‌ها'), findsOneWidget);
        expect(find.byTooltip('پروفایل و تنظیمات'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await go(tester, '/assistant');
        expect(find.byTooltip('ارسال پیام'), findsOneWidget);
        expect(find.byTooltip('انتخاب عبارت صوتی'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        semantics.dispose();
        await unmountApp(tester, repo);
      }
    },
  );
  testWidgets('onboarding is three slides and skipping is persisted', (
    tester,
  ) async {
    final repo = await mountApp(tester, signedIn: false, route: '/welcome');
    try {
      await tester.runAsync(() => repo.configure({'onboarded': false}));
      await settle(tester);
      expect(find.text('درگاه یکپارچه خدمات شهروندی'), findsOneWidget);
      expect(find.text('بعدی'), findsOneWidget);
      await tapText(tester, 'بعدی');
      expect(find.text('قبلی'), findsOneWidget);
      await tapText(tester, 'بعدی');
      expect(find.text('شروع تجربه'), findsOneWidget);
      await tapText(tester, 'قبلی');
      expect(find.text('بعدی'), findsOneWidget);
      await tapText(tester, 'رد کردن معرفی');
      expect(repo.settings.flag('onboarded'), true);
      expect(find.byKey(const Key('login-phone')), findsOneWidget);
      expect(find.byKey(const Key('login-sso')), findsOneWidget);
    } finally {
      await unmountApp(tester, repo);
    }
  });
  testWidgets(
    'assistant survives reset and renders user messages with RTL alignment',
    (tester) async {
      final repo = await mountApp(tester, route: '/assistant');
      try {
        final previous = repo.all('conversation').last.id;
        await go(tester, '/demo');
        await tester.runAsync(() => repo.reset(confirmed: true));
        // Reset reloads seed settings (reduceMotion: false); restore the
        // mountApp convention so AssistantPresence does not block settle.
        await tester.runAsync(() => repo.configure({'reduceMotion': true}));
        await settle(tester);
        expect(repo.all('conversation'), isEmpty);
        await go(tester, '/assistant');
        expect(repo.all('conversation'), hasLength(1));
        final input = find.byKey(const Key('chat-input'));
        await tester.enterText(input, 'گزارش مشکل محلی');
        await tapKey(tester, 'chat-send');
        expect(
          repo.all('message').where((e) => e.text('sender') == 'user'),
          hasLength(1),
        );
        final bubble = find.ancestor(
          of: find.text('گزارش مشکل محلی').last,
          matching: find.byType(Align),
        );
        expect(
          tester.widget<Align>(bubble.first).alignment,
          AlignmentDirectional.centerEnd,
        );
        expect(
          repo
              .all('message')
              .every(
                (e) =>
                    e.text('conversationId') ==
                    repo.all('conversation').last.id,
              ),
          true,
        );
        expect(previous, isNotEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        await unmountApp(tester, repo);
      }
    },
  );
}
