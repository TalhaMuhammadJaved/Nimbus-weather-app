import 'dart:convert';

import 'city_model.dart';

FavoritesResponse favoritesResponseFromJson(String str) =>
    FavoritesResponse.fromJson(json.decode(str));

class FavoritesResponse {
  List<FavoriteItem> data;
  int total;

  FavoritesResponse({required this.data, required this.total});

  factory FavoritesResponse.fromJson(Map<String, dynamic> json) {
    final list = json["data"] as List<dynamic>? ?? [];
    final items = list.map((x) => FavoriteItem.fromJson(x)).toList();
    final meta = json["meta"] as Map<String, dynamic>?;
    return FavoritesResponse(
      data: items,
      total: (meta?["total"] as num?)?.toInt() ?? items.length,
    );
  }
}

class FavoriteItem {
  int id;
  String? note;
  DateTime? createdAt;
  City city;

  FavoriteItem({
    required this.id,
    this.note,
    this.createdAt,
    required this.city,
  });

  factory FavoriteItem.fromJson(Map<String, dynamic> json) => FavoriteItem(
    id: (json["id"] as num).toInt(),
    note: json["note"],
    createdAt: json["createdAt"] != null
        ? DateTime.tryParse(json["createdAt"])
        : null,
    city: City.fromJson(json["city"] ?? {}),
  );

  FavoriteItem copyWith({int? id, String? note, DateTime? createdAt, City? city}) {
    return FavoriteItem(
      id: id ?? this.id,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      city: city ?? this.city,
    );
  }
}
