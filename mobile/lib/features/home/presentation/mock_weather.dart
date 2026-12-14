import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/localization/catalog.dart';

enum MockWeatherCondition { clear, partlyCloudy, cloudy, rainy, snowy }

class MockWeather {
  const MockWeather({
    required this.condition,
    required this.tempC,
  });

  final MockWeatherCondition condition;
  final int tempC;

  IconData get icon => switch (condition) {
    MockWeatherCondition.clear => Symbols.sunny_rounded,
    MockWeatherCondition.partlyCloudy => Symbols.partly_cloudy_day_rounded,
    MockWeatherCondition.cloudy => Symbols.cloud_rounded,
    MockWeatherCondition.rainy => Symbols.rainy_rounded,
    MockWeatherCondition.snowy => Symbols.weather_snowy_rounded,
  };

  String get label => switch (condition) {
    MockWeatherCondition.clear => L.message738,
    MockWeatherCondition.partlyCloudy => L.message739,
    MockWeatherCondition.cloudy => L.message740,
    MockWeatherCondition.rainy => L.message741,
    MockWeatherCondition.snowy => L.message742,
  };
}

/// Deterministic mock weather for a region/day (demo-stable, no network).
MockWeather mockWeatherFor(String regionId, DateTime now) {
  final dayKey = '${now.year}-${now.month}-${now.day}';
  final seed = Object.hash(regionId, dayKey).abs();
  const conditions = MockWeatherCondition.values;
  final condition = conditions[seed % conditions.length];
  final tempC = 5 + (seed % 26); // 5–30 °C
  return MockWeather(condition: condition, tempC: tempC);
}
