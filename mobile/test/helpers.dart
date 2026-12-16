import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moi/app/app.dart';
import 'package:moi/app/app_providers.dart';
import 'package:moi/data/demo_repository.dart';
import 'unit/repository_test.dart' as fixtures;

Future<DemoRepository> mountApp(
  WidgetTester tester, {
  String route = '/home',
  Size size = const Size(390, 844),
  double scale = 1,
  bool dark = false,
  bool signedIn = true,
  Future<DemoRepository> Function()? create,
}) async {
  // Real devices must retain their physical pixel ratio: overriding it makes
  // the native keyboard inset larger than the logical viewport.
  if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  final repo = (await tester.runAsync(create ?? fixtures.createRepository))!;
  await tester.runAsync(() async {
    await repo.configure({
      'theme': dark ? 'dark' : 'light',
      'textScale': scale,
      'reduceMotion': true,
    });
    if (!signedIn) await repo.logout();
  });
  await tester.runAsync(() async {
    final font = FontLoader('Vazirmatn')
      ..addFont(rootBundle.load('assets/fonts/Vazirmatn-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Vazirmatn-Bold.ttf'));
    await font.load();
    final cairo = FontLoader('Cairo')
      ..addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    await cairo.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    // material_symbols_icons — required so goldens don't flake on missing glyphs.
    final symbolsRounded = FontLoader('MaterialSymbolsRounded')
      ..addFont(
        rootBundle.load(
          'packages/material_symbols_icons/lib/fonts/MaterialSymbolsRounded.ttf',
        ),
      );
    await symbolsRounded.load();
    final symbolsOutlined = FontLoader('MaterialSymbolsOutlined')
      ..addFont(
        rootBundle.load(
          'packages/material_symbols_icons/lib/fonts/MaterialSymbolsOutlined.ttf',
        ),
      );
    await symbolsOutlined.load();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [repositoryProvider.overrideWith((ref) => repo)],
      child: CitizenApp(initialLocation: route),
    ),
  );
  await settle(tester);

  return repo;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> go(WidgetTester tester, String route) async {
  final context = tester.element(find.byType(Scaffold).first);
  ScaffoldMessenger.of(context).clearSnackBars();
  GoRouter.of(context).go(route);
  await settle(tester);
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (tester.binding is LiveTestWidgetsFlutterBinding) {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }
  if (finder.evaluate().isEmpty) {
    // Prefer the page column scroll view — not nested PageViews (banners).
    final page = find.byType(SingleChildScrollView);
    final scrollable = page.evaluate().isNotEmpty
        ? find
              .descendant(of: page.last, matching: find.byType(Scrollable))
              .first
        : find.byType(Scrollable).last;
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(0);
    await tester.pump();
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await tester.drag(scrollable, const Offset(0, -260));
      await tester.pumpAndSettle();
    }
  }
  expect(
    finder,
    findsWidgets,
    reason: 'Control must be reachable by scrolling',
  );
  await Scrollable.ensureVisible(tester.element(finder.last), alignment: .5);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await reveal(tester, finder);
  await tester.tap(finder.last);
  await settle(tester);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await reveal(tester, finder);
  await tester.tap(finder.last);
  await settle(tester);
}

Future<void> selectOption(
  WidgetTester tester,
  Finder dropdown,
  String option,
) async {
  await reveal(tester, dropdown);
  await tester.tap(dropdown.last);
  await settle(tester);
  await tapText(tester, option);
}

Future<void> unmountApp(WidgetTester tester, DemoRepository repo) async {
  await tester.pumpWidget(const SizedBox.shrink());
  var completed = false;
  Object? failure;
  final closing = repo.close().then(
    (_) {
      completed = true;
    },
    onError: (Object e) {
      completed = true;
      failure = e;
    },
  );
  for (var i = 0; i < 100 && !completed; i++) {
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
  }
  if (!completed) {
    throw StateError(
      'Repository did not close after pumping pending asynchronous work',
    );
  }
  await closing;
  if (failure != null) throw failure!;
}
