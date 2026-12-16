import 'catalog.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../../domain/rules/rules.dart';

String fa(Object? value) {
  var result = '$value';
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll('$i', L.message018[i]);
  }
  return result;
}

/// Formats a money integer with thousand separators, then Persian digits.
String faAmount(Object? value) {
  final n = value is num ? value.round() : int.tryParse('$value') ?? 0;
  final grouped = n.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return fa(n < 0 ? '-$grouped' : grouped);
}

DateTime _iranLocal(DateTime date) =>
    date.toUtc().add(const Duration(hours: 3, minutes: 30));

String displayDate(String iso, {bool time = false}) {
  if (iso.isEmpty) return '—';
  final date = _iranLocal(DateTime.parse(iso));
  final j = Jalali.fromDateTime(date);
  final d =
      '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
  return fa(
    time
        ? '$d · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}'
        : d,
  );
}

/// Readable Jalali calendar line without year, e.g. `دوشنبه ۲۳ آذر`.
/// Uses the date's local calendar day (pass [DateTime.now] for today).
String displayJalaliCalendar(DateTime date) {
  final j = Jalali.fromDateTime(date.toLocal());
  final f = j.formatter;
  return fa('${f.wN} ${f.d} ${f.mN}');
}

String statusLabel(String status) =>
    const {
      'draft': L.message019,
      'submitted': L.message020,
      'routed': L.message021,
      'underReview': L.message022,
      'actionRequired': L.message023,
      'resolved': L.message024,
      'closed': L.message025,
      'cancelled': L.message026,
      'confirmed': L.message027,
      'rescheduled': L.message028,
      'completed': L.message029,
      'success': L.message030,
      'failed': L.message031,
      'pending': L.message032,
      'active': L.message033,
      'full': L.message034,
      'frozen': L.message787,
      'refunded': L.message795,
    }[status] ??
    status;
String errorMessage(Object error) =>
    error is DemoFailure ? error.message : L.message035;
