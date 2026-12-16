import '../core/localization/catalog.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../domain/entities/entity.dart';
import '../domain/repositories/contracts.dart';
import '../domain/rules/rules.dart';
import '../core/demo/demo_clock.dart';
import 'app_database.dart';
part 'case_operations.dart';
part 'engagement_operations.dart';
part 'booking_operations.dart';
part 'wallet_operations.dart';

class DemoRepository extends ChangeNotifier
    implements CaseRepository, IssueRepository {
  DemoRepository(this.database, this.seed);
  final AppDatabase database;
  final List<Entity> seed;
  Map<String, Entity> _state = {};
  Future<void> _queue = Future<void>.value();
  final _changes = StreamController<void>.broadcast();
  bool _disposed = false;
  bool _closed = false;
  /// Bump when asset seed catalog changes so existing installs reseed.
  static const currentSeedVersion = 10;
  static const privateKinds = {
    'case',
    'draft',
    'issue',
    'event',
    'notification',
    'appointment',
    'payment',
    'wallet',
    'vote',
    'suggestion',
    'enrollment',
    'conversation',
    'message',
    'feedback',
    'attachment',
  };
  Future<void> initialize() async {
    final rows = await database.load();
    _state = {for (final e in rows) '${e.kind}/${e.id}': e};
    final storedVersion = _state['settings/app']?.number('seedVersion') ?? 0;
    if (_state.isEmpty || storedVersion != currentSeedVersion) {
      final user = _state['settings/app']?.text('userId') ?? '';
      final onboarded = _state['settings/app']?.flag('onboarded') ?? false;
      final fresh = {for (final e in seed) '${e.kind}/${e.id}': e};
      if (user.isNotEmpty) {
        fresh['settings/app'] = fresh['settings/app']!.copy({
          'userId': user,
          'onboarded': onboarded,
        });
      }
      await database.commit(_state, fresh);
      _state = fresh;
    }
    if (settings.number('seedVersion') != currentSeedVersion) {
      throw const DemoFailure('version', L.message657);
    }
  }

  Entity get settings => _state['settings/app']!;
  String get userId => settings.text('userId');
  bool get signedIn => userId.isNotEmpty;
  Entity? get profile => _state['profile/$userId'];
  String get regionId => profile?.regionId ?? 'TEH-CITY-D06';
  DemoClock get clock =>
      DemoClock(offsetMinutes: settings.number('clockOffset'));
  Entity? get(String kind, String id) {
    final value = _state['$kind/$id'];
    if (privateKinds.contains(kind) &&
        (value?.ownerId != userId || !signedIn)) {
      return null;
    }
    return value;
  }

  List<Entity> all(String kind) => _state.values
      .where(
        (e) =>
            e.kind == kind &&
            (!privateKinds.contains(kind) || signedIn && e.ownerId == userId),
      )
      .toList(growable: false);
  List<Entity> local(String kind) => all(
    kind,
  ).where((e) => e.regionId.isEmpty || e.regionId == regionId).toList();

  /// True when [service] lists [activeRegionId], or shares the same city parent
  /// with any listed urban district (covers user-created districts).
  bool servesRegion(Entity service, [String? activeRegionId]) {
    final id = activeRegionId ?? regionId;
    final ids = service.items('regionIds');
    if (ids.isEmpty || ids.contains(id)) return true;
    final activeParent = get('region', id)?.text('parentId') ?? '';
    if (activeParent.isEmpty) return false;
    return ids.any((listed) {
      final listedId = listed?.toString() ?? '';
      return listedId.isNotEmpty &&
          get('region', listedId)?.text('parentId') == activeParent;
    });
  }

  String name(String kind, String id) => get(kind, id)?.title ?? L.message658;
  @override
  List<Entity> get myCases =>
      all('case')
        ..sort((a, b) => b.text('updatedAt').compareTo(a.text('updatedAt')));
  @override
  Entity? caseById(String id) => get('case', id);
  @override
  List<Entity> timeline(String id) => caseById(id) == null
      ? []
      : (all('event').where((e) => e.text('caseId') == id).toList()
          ..sort((a, b) {
            final order = a.text('occurredAt').compareTo(b.text('occurredAt'));
            return order != 0 ? order : a.id.compareTo(b.id);
          }));
  @override
  Stream<List<Entity>> watchMyCases() async* {
    yield myCases;
    yield* _changes.stream.map((_) => myCases);
  }

  int get unreadCount =>
      all('notification').where((e) => !e.flag('isRead')).length;
  void assertReadable(String kind) {
    if (settings.text('forcedError') == kind) {
      throw const DemoFailure('simulatedFailure', L.message659);
    }
  }

  Future<void> checkRead(String kind) async {
    if (settings.number('latency') > 0) {
      await Future<void>.delayed(
        Duration(milliseconds: settings.number('latency')),
      );
    }
    assertReadable(kind);
  }

  Future<T> _write<T>(
    String operation,
    T Function(_Transaction tx) action, {
    bool authenticated = true,
    String? fault,
  }) {
    final expectedUser = userId;
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        if (authenticated && (expectedUser.isEmpty || expectedUser != userId)) {
          throw const DemoFailure('permissionDenied', L.message660);
        }
        if (fault != null) await checkRead(fault);
        final tx = _Transaction(
          Map.of(_state),
          operation == 'DemoReset' ? const DemoClock().iso : clock.iso,
          userId,
        );
        final result = action(tx);
        tx.audit(operation);
        await database.commit(_state, tx.rows);
        _state = tx.rows;
        if (!_disposed) {
          notifyListeners();
          _changes.add(null);
        }
        completer.complete(result);
      } catch (error, stack) {
        completer.completeError(error, stack);
      }
    });
    return completer.future;
  }

  Future<void> configure(Map<String, dynamic> values) =>
      _write('SettingsChanged', (tx) {
        const allowed = {
          'theme',
          'textScale',
          'highContrast',
          'reduceMotion',
          'latency',
          'forcedError',
          'paymentFails',
          'scenario',
          'scenarioStep',
          'onboarded',
          'searchHistory',
        };
        tx.put(
          tx
              .required('settings', 'app')
              .copy(
                Map.fromEntries(
                  values.entries.where((e) => allowed.contains(e.key)),
                ),
              ),
        );
      }, authenticated: false);
  Future<void> login(String id) => _write('DemoLogin', (tx) {
    tx.required('profile', id);
    tx.put(
      tx.required('settings', 'app').copy({'userId': id, 'onboarded': true}),
    );
  }, authenticated: false);
  Future<void> logout() => _write('DemoLogout', (tx) {
    tx.put(tx.required('settings', 'app').copy({'userId': ''}));
  });
  Future<void> selectRegion(String id) => _write('RegionSelected', (tx) {
    if (tx.required('region', id).text('level') != 'urbanDistrict') {
      throw const DemoFailure('validation', L.message639);
    }
    tx.put(tx.required('profile', tx.user).copy({'regionId': id}));
  });
  Future<Entity> createUrbanDistrict({
    required String title,
    required String parentId,
  }) => _write('RegionCreated', (tx) {
    final name = title.trim();
    if (name.isEmpty) throw const DemoFailure('validation', L.message704);
    final parent = tx.required('region', parentId);
    if (parent.text('level') != 'city') {
      throw const DemoFailure('validation', L.message705);
    }
    return tx.make('region', 'REG', {
      'title': name,
      'level': 'urbanDistrict',
      'parentId': parentId,
      'ownerId': '',
    });
  });
  Future<void> updateUrbanDistrict(
    String id, {
    required String title,
    required String parentId,
  }) => _write('RegionUpdated', (tx) {
    final region = tx.required('region', id);
    if (region.text('level') != 'urbanDistrict') {
      throw const DemoFailure('validation', L.message639);
    }
    final name = title.trim();
    if (name.isEmpty) throw const DemoFailure('validation', L.message704);
    final parent = tx.required('region', parentId);
    if (parent.text('level') != 'city') {
      throw const DemoFailure('validation', L.message705);
    }
    tx.put(
      region.copy({
        'title': name,
        'parentId': parentId,
        'updatedAt': tx.now,
      }),
    );
  });
  Future<void> deleteUrbanDistrict(String id, {required bool confirmed}) =>
      _write('RegionDeleted', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message662);
        final region = tx.required('region', id);
        if (region.text('level') != 'urbanDistrict') {
          throw const DemoFailure('validation', L.message639);
        }
        if (tx.required('profile', tx.user).text('regionId') == id) {
          throw const DemoFailure('validation', L.message706);
        }
        tx.rows.remove('region/$id');
      });
  Future<void> updateProfile({List<String>? interests, bool? notifications}) =>
      _write('PreferencesUpdated', (tx) {
        tx.put(
          tx.required('profile', tx.user).copy({
            'interests': ?interests,
            'notifications': ?notifications,
          }),
        );
      });
  Future<void> advanceTime(int minutes) => _write('ClockAdvanced', (tx) {
    if (minutes < 0) throw const DemoFailure('validation', L.message661);
    final s = tx.required('settings', 'app');
    tx.put(s.copy({'clockOffset': s.number('clockOffset') + minutes}));
  });
  Future<void> reset({required bool confirmed, bool keepSession = true}) =>
      _write('DemoReset', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message662);
        final user = tx.user;
        tx.rows.clear();
        for (final e in seed) {
          tx.put(e);
        }
        if (keepSession && user.isNotEmpty) {
          tx.put(
            tx.required('settings', 'app').copy({
              'userId': user,
              'onboarded': true,
            }),
          );
        }
      }, authenticated: false);
  Future<void> markNotification(String id) => _write(
    'NotificationRead',
    (tx) => tx.put(tx.owned('notification', id).copy({'isRead': true})),
  );
  Future<void> markAllRead() => _write('NotificationsRead', (tx) {
    for (final e
        in tx.list('notification').where((e) => e.ownerId == tx.user)) {
      tx.put(e.copy({'isRead': true}));
    }
  });
  Future<void> deleteNotification(String id) =>
      _write('NotificationDeleted', (tx) {
        tx.owned('notification', id);
        tx.rows.remove('notification/$id');
      });
  Future<void> generateNotification() => _write(
    'DemoNotification',
    (tx) => tx.notify(L.message663, L.message664, '/home'),
  );
  Future<void> rememberSearch(String query) async {
    final value = normalizePersian(query);
    if (value.isEmpty) return;
    await configure({
      'searchHistory': [
        value,
        ...settings
            .items('searchHistory')
            .cast<String>()
            .where((e) => e != value),
      ].take(6).toList(),
    });
  }

  @override
  Future<Entity> createDraft({
    String serviceId = 'SRV-002',
    String caseType = 'serviceApplication',
    Map<String, dynamic> values = const {},
  }) => _createDraft(serviceId, caseType, values);
  @override
  Future<void> saveDraft(String id, Map<String, dynamic> values) =>
      _saveDraft(id, values);
  @override
  Future<Entity> submitDraft(
    String id, {
    required bool confirmed,
    bool incidentConfirmed = false,
  }) => _submitDraft(id, confirmed, incidentConfirmed);
  @override
  Future<void> transitionCase(
    String id,
    String next, {
    String explanation = '',
  }) => _transition(id, next, explanation);
  @override
  void dispose() {
    if (!_disposed) {
      _disposed = true;
      super.dispose();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _queue;
    await _changes.close();
    await database.close();
    dispose();
  }
}

class _Transaction {
  _Transaction(this.rows, this.now, this.user);
  final Map<String, Entity> rows;
  final String now;
  final String user;
  Entity required(String kind, String id) =>
      rows['$kind/$id'] ?? (throw const DemoFailure('notFound', L.message665));
  Entity owned(String kind, String id) {
    final e = required(kind, id);
    if (user.isEmpty || e.ownerId != user) {
      throw const DemoFailure('permissionDenied', L.message666);
    }
    return e;
  }

  List<Entity> list(String kind) =>
      rows.values.where((e) => e.kind == kind).toList();
  void put(Entity e) {
    rows['${e.kind}/${e.id}'] = e;
  }

  String nextId(String prefix) {
    final settings = required('settings', 'app');
    final sequence = settings.number('sequence') + 1;
    put(settings.copy({'sequence': sequence}));
    return '$prefix-DEMO-${sequence.toString().padLeft(6, '0')}';
  }

  Entity make(String kind, String prefix, Map<String, dynamic> values) {
    final e = Entity(kind, nextId(prefix), {
      'ownerId': user,
      'createdAt': now,
      'updatedAt': now,
      'isDemo': true,
      ...values,
    });
    put(e);
    return e;
  }

  void notify(String title, String body, String target) {
    make('notification', 'NTF', {
      'title': title,
      'body': body,
      'target': target,
      'type': 'event',
      'publisher': L.message667,
      'isRead': false,
    });
  }

  void event(Entity c, String type, String message, {String from = ''}) {
    make('event', 'EVT', {
      'caseId': c.id,
      'type': type,
      'message': message,
      'fromStatus': from,
      'status': c.status,
      'authorityId': c.text('authorityId'),
      'occurredAt': now,
    });
  }

  void audit(String operation) {
    make('audit', 'LOG', {
      'operation': operation,
      'result': 'success',
      'occurredAt': now,
    });
    final logs = list('audit');
    if (logs.length > 100) {
      for (final e in logs.take(logs.length - 100)) {
        rows.remove('audit/${e.id}');
      }
    }
  }
}
