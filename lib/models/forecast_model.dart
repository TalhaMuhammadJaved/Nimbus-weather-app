import 'dart:convert';

import 'condition_model.dart';

List<ForecastDay> forecastListFromJson(String str) {
  final decoded = json.decode(str);
  final List<dynamic> list = decoded['data'] ?? [];
  return list.map((x) => ForecastDay.fromJson(x)).toList();
}

class ForecastDay {
  String? date;
  String? weekday;
  double? highC;
  double? lowC;
  int? rainChance;
  Condition? condition;

  ForecastDay({
    this.date,
    this.weekday,
    this.highC,
    this.lowC,
    this.rainChance,
    this.condition,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) => ForecastDay(
    date: json["date"],
    weekday: json["weekday"],
    highC: (json["highC"] as num?)?.toDouble(),
    lowC: (json["lowC"] as num?)?.toDouble(),
    rainChance: (json["rainChance"] as num?)?.toInt(),
    condition: json["condition"] == null
        ? null
        : Condition.fromJson(json["condition"]),
  );

  Map<String, dynamic> toJson() => {
    "date": date,
    "weekday": weekday,
    "highC": highC,
    "lowC": lowC,
    "rainChance": rainChance,
    "condition": condition?.toJson(),
  };
}
