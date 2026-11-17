import 'package:drift/native.dart';
import 'package:integration_test/integration_test.dart';
import 'package:moi/core/demo/seed_service.dart';
import 'package:moi/data/app_database.dart';
import 'package:moi/data/demo_repository.dart';
import '../test/journeys.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerJourneys(
    create: () async {
      final repo = DemoRepository(
        AppDatabase(NativeDatabase.memory()),
        await const SeedService().load(),
      );
      await repo.initialize();
      await repo.login('USR-DEMO-001');
      return repo;
    },
  );
}
