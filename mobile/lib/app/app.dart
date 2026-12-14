import '../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/design_system/theme.dart';
import 'app_providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class CitizenApp extends ConsumerStatefulWidget {
  const CitizenApp({super.key, this.initialLocation = '/home'});
  final String initialLocation;
  @override
  ConsumerState<CitizenApp> createState() => _CitizenAppState();
}

class _CitizenAppState extends ConsumerState<CitizenApp> {
  late final GoRouter router = createRouter(
    ref.read(repositoryProvider),
    initialLocation: widget.initialLocation,
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(repositoryProvider).settings;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: L.message003,
      routerConfig: router,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: appTheme(highContrast: settings.flag('highContrast')),
      darkTheme: appTheme(
        dark: true,
        highContrast: settings.flag('highContrast'),
      ),
      themeMode: switch (settings.text('theme')) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      themeAnimationDuration: settings.flag('reduceMotion')
          ? Duration.zero
          : const Duration(milliseconds: 200),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final dark = Theme.of(context).brightness == Brightness.dark;
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          behavior: HitTestBehavior.translucent,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: Brand.systemOverlay(dark: dark),
            child: MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1) * settings.decimal('textScale', 1),
                ),
                disableAnimations:
                    settings.flag('reduceMotion') || media.disableAnimations,
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }
}
