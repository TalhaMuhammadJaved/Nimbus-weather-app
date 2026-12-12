// To parse this JSON data, do
//
//     final user = userFromJson(jsonString);

import 'dart:convert';

Response userFromJson(String str) => Response.fromJson(json.decode(str));

String userToJson(Response data) => json.encode(data.toJson());

class Response {
  final User user;

  Response({
    required this.user,
  });

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    user: User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {
    "user": user.toJson(),
  };
}

class User {
  final int id;
  final String name;
  final String email;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    createdAt: DateTime.parse(json["createdAt"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "createdAt": createdAt.toIso8601String(),
  };
}