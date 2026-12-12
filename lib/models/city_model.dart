import 'package:untitled/models/weather_model.dart';

class Coordinates {
  double? lat;
  double? lon;

  Coordinates({this.lat, this.lon});

  factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
    lat: (json["lat"] as num?)?.toDouble(),
    lon: (json["lon"] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {"lat": lat, "lon": lon};
}

class City {
  String? id;
  String? name;
  String? country;
  String? region;
  String? tagline;
  int? population;
  String? timezone;
  Coordinates? coordinates;
  Weather? weather;

  City({
    this.id,
    this.name,
    this.country,
    this.region,
    this.tagline,
    this.population,
    this.timezone,
    this.coordinates,
    this.weather,
  });

  factory City.fromJson(Map<String, dynamic> json) => City(
    id: json["id"],
    name: json["name"],
    country: json["country"],
    region: json["region"],
    tagline: json["tagline"],
    population: json["population"],
    timezone: json["timezone"],
    coordinates: json["coordinates"] == null
        ? null
        : Coordinates.fromJson(json["coordinates"]),
    weather: json["weather"] == null ? null : Weather.fromJson(json["weather"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "country": country,
    "region": region,
    "tagline": tagline,
    "population": population,
    "timezone": timezone,
    "coordinates": coordinates?.toJson(),
    "weather": weather?.toJson(),
  };
}
