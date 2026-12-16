import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers.dart';

void main() {
  const screens = {
    'home': '/home',
    'services': '/services',
    'service_detail': '/services/SRV-002',
    'inbox': '/inbox',
    'case_detail': '/inbox/CASE-DEMO-000218',
    'area': '/area',
    'civic': '/civic',
    'news': '/news/NEWS-001',
    'public': '/public',
    'assistant': '/assistant',
    'review': '/assistant/drafts/DRF-DEMO-000001',
    'login': '/welcome',
    'form_error': '/services/SRV-016/apply',
    'receipt': '/services/SRV-001/receipt?caseId=CASE-DEMO-000218',
  };
  for (final viewport in [
    ('mobile', const Size(390, 844)),
    ('narrow', const Size(320, 740)),
  ]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} ${viewport.$1}', (tester) async {
        final repo = await mountApp(
          tester,
          route: entry.value,
          size: viewport.$2,
          signedIn: entry.key != 'login',
        );
        try {
          if (entry.key == 'form_error') {
            await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
            await tapKey(tester, 'next-step');
          }
          expect(tester.takeException(), isNull);
          // Extra frames so PageView/banner indicators settle before capture.
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('baselines/${entry.key}_${viewport.$1}.png'),
          );
        } finally {
          await unmountApp(tester, repo);
        }
      });
    }
  }
  testWidgets('home dark tablet', (tester) async {
    final repo = await mountApp(
      tester,
      dark: true,
      size: const Size(1024, 768),
    );
    try {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('baselines/home_dark_tablet.png'),
      );
    } finally {
      await unmountApp(tester, repo);
    }
  });
}
