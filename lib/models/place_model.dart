import 'dart:convert';

List<Place> placesListFromJson(String str) {
  final decoded = json.decode(str);
  final List<dynamic> list = decoded['data'] ?? [];
  return list.map((x) => Place.fromJson(x)).toList();
}

class Place {
  String? id;
  String? name;
  String? type;

  Place({this.id, this.name, this.type});

  factory Place.fromJson(Map<String, dynamic> json) =>
      Place(id: json["id"], name: json["name"], type: json["type"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name, "type": type};
}
