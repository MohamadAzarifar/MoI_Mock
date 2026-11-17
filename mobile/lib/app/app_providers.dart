import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/demo_repository.dart';

final repositoryProvider = ChangeNotifierProvider<DemoRepository>(
  (ref) => throw StateError('Repository must be injected at bootstrap'),
);
