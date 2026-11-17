class DemoClock {
  const DemoClock({this.offsetMinutes = 0});
  final int offsetMinutes;
  static final base = DateTime.parse('2026-11-17T05:30:00Z');
  DateTime get now => base.add(Duration(minutes: offsetMinutes));
  String get iso => now.toIso8601String();
  bool expired(String isoDate) => !DateTime.parse(isoDate).isAfter(now);
}
