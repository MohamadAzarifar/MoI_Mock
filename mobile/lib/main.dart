import 'core/localization/catalog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'app/app.dart';
import 'app/app_providers.dart';
import 'core/demo/seed_service.dart';
import 'core/design_system/components.dart';
import 'core/design_system/theme.dart';
import 'data/app_database.dart';
import 'data/demo_repository.dart';
import 'features/onboarding/presentation/iran_outline_illustration.dart';

const _splashBg = Brand.ink;
const _splashAccent = Brand.sky;
const _splashTagline = Brand.warning;
const _splashMinDuration = Duration(seconds: 15);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Vazirmatn',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Cairo',
    ], await rootBundle.loadString('assets/fonts/Cairo-OFL.txt'));
  });
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<DemoRepository> future = load();
  Future<DemoRepository> load() async {
    final started = DateTime.now();
    final repository = DemoRepository(
      AppDatabase(),
      await const SeedService().load(),
    );
    try {
      await repository.initialize();
      final minDuration = kIsWeb ? Duration.zero : _splashMinDuration;
      final remaining = minDuration - DateTime.now().difference(started);
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
      return repository;
    } catch (_) {
      await repository.close();
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<DemoRepository>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return ProviderScope(
          overrides: [repositoryProvider.overrideWith((ref) => snapshot.data!)],
          child: const CitizenApp(),
        );
      }
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: _splashBg,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: _splashBg,
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarContrastEnforced: false,
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(),
          home: Scaffold(
            backgroundColor: _splashBg,
            body: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: _splashBg),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00023047),
                        Color(0x22023047),
                        Color(0xB3023047),
                        Brand.ink,
                      ],
                      stops: [0, .45, .78, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Brand.spaceXl,
                    ),
                    child: Column(
                      children: [
                        const Spacer(flex: 2),
                        const SizedBox(
                          width: 220,
                          height: 220,
                          child: IranOutlineIllustration(),
                        ),
                        const SizedBox(height: Brand.spaceXl),
                        const Text(
                          L.message003,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: Brand.spaceMd),
                        Text(
                          L.message594,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _splashTagline.withValues(alpha: .95),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(flex: 3),
                        if (snapshot.hasError) ...[
                          const DemoLabel(text: L.message621),
                          const SizedBox(height: Brand.spaceMd),
                          FilledButton(
                            onPressed: () => setState(() {
                              future = load();
                              future.ignore();
                            }),
                            child: const Text(L.message012),
                          ),
                        ] else
                          LoadingAnimationWidget.staggeredDotsWave(
                            color: _splashAccent,
                            size: 42,
                          ),
                        const SizedBox(height: Brand.spaceXl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
