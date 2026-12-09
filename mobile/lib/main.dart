import 'core/localization/catalog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app/app.dart';
import 'app/app_providers.dart';
import 'core/demo/seed_service.dart';
import 'core/design_system/components.dart';
import 'core/design_system/theme.dart';
import 'data/app_database.dart';
import 'data/demo_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Vazirmatn',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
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
    final repository = DemoRepository(
      AppDatabase(),
      await const SeedService().load(),
    );
    try {
      await repository.initialize();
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
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: appTheme(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Symbols.hub_rounded,
                    size: 80,
                    color: Brand.primary,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    L.message003,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Text(L.message620),
                  const SizedBox(height: 24),
                  if (snapshot.hasError) ...[
                    const DemoLabel(text: L.message621),
                    FilledButton(
                      onPressed: () => setState(() {
                        future = load();
                        future.ignore();
                      }),
                      child: const Text(L.message012),
                    ),
                  ] else
                    const CircularProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
