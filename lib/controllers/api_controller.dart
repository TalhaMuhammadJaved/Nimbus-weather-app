import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled/constants/keys.dart';
import 'package:untitled/constants/routes.dart';

class ApiController {
  static const Duration _timeout = Duration(seconds: 25);

  Future<void> _saveToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedToken = await prefs.setString(AppKeys.tokenKey, token);
    debugPrint('Token saved: $savedToken');
  }

  Future<String> _retrieveToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppKeys.tokenKey) ?? "";
  }

  Future<void> clearToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.tokenKey);
  }

  Future<bool> checkIfOnline() async {
    try {
      await InternetAddress.lookup('google.com');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, String>> _buildHeaders({bool isSecured = false}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (isSecured) {
      final token = await _retrieveToken();
      if (token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<void> _handleUnauthorizedIfNeeded({
    required int statusCode,
    required bool isSecured,
    required bool handleUnauthorized,
  }) async {
    if (statusCode == 401 && isSecured && handleUnauthorized) {
      await clearToken();
      if (Get.currentRoute != AppRoutes.sessionExpired) {
        Get.offAllNamed(AppRoutes.sessionExpired);
      }
    }
  }

  Future<(int, String)> post({
    required String url,
    required Map<String, dynamic> body,
    bool isSecured = false,
    bool isLogin = false,
    bool handleUnauthorized = true,
  }) async {
    final headers = await _buildHeaders(isSecured: isSecured);

    try {
      Uri apiURL = Uri.parse(url);
      final request = await http
          .post(apiURL, headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
      int statusCode = request.statusCode;
      String response = request.body;

      if (isLogin && (statusCode == 200 || statusCode == 201)) {
        String token = jsonDecode(response)["token"];
        await _saveToken(token);
      }

      await _handleUnauthorizedIfNeeded(
        statusCode: statusCode,
        isSecured: isSecured,
        handleUnauthorized: handleUnauthorized,
      );
      return (statusCode, response);
    } on SocketException {
      return (707, "No internet connection");
    } on TimeoutException {
      return (600, "Request timed out. Please try again.");
    } catch (e) {
      return (600, "Something went wrong!");
    }
  }

  Future<(int, String)> get({
    required String url,
    bool isSecured = false,
    bool handleUnauthorized = true,
  }) async {
    final headers = await _buildHeaders(isSecured: isSecured);

    try {
      Uri apiURL = Uri.parse(url);
      final request = await http.get(apiURL, headers: headers).timeout(_timeout);

      int statusCode = request.statusCode;
      String response = request.body;

      await _handleUnauthorizedIfNeeded(
        statusCode: statusCode,
        isSecured: isSecured,
        handleUnauthorized: handleUnauthorized,
      );
      return (statusCode, response);
    } on SocketException {
      return (707, "No internet connection");
    } on TimeoutException {
      return (600, "Request timed out. Please try again.");
    } catch (e) {
      return (600, "Something went wrong!");
    }
  }

  Future<(int, String)> patch({
    required String url,
    required Map<String, dynamic> body,
    bool isSecured = true,
    bool handleUnauthorized = true,
  }) async {
    final headers = await _buildHeaders(isSecured: isSecured);

    try {
      Uri apiURL = Uri.parse(url);
      final request = await http
          .patch(apiURL, headers: headers, body: jsonEncode(body))
          .timeout(_timeout);

      int statusCode = request.statusCode;
      String response = request.body;

      await _handleUnauthorizedIfNeeded(
        statusCode: statusCode,
        isSecured: isSecured,
        handleUnauthorized: handleUnauthorized,
      );
      return (statusCode, response);
    } on SocketException {
      return (707, "No internet connection");
    } on TimeoutException {
      return (600, "Request timed out. Please try again.");
    } catch (e) {
      return (600, "Something went wrong!");
    }
  }

  Future<(int, String)> delete({
    required String url,
    bool isSecured = true,
    bool handleUnauthorized = true,
  }) async {
    final headers = await _buildHeaders(isSecured: isSecured);

    try {
      Uri apiURL = Uri.parse(url);
      final request = await http
          .delete(apiURL, headers: headers)
          .timeout(_timeout);

      int statusCode = request.statusCode;
      String response = request.body;

      await _handleUnauthorizedIfNeeded(
        statusCode: statusCode,
        isSecured: isSecured,
        handleUnauthorized: handleUnauthorized,
      );
      return (statusCode, response);
    } on SocketException {
      return (707, "No internet connection");
    } on TimeoutException {
      return (600, "Request timed out. Please try again.");
    } catch (e) {
      return (600, "Something went wrong!");
    }
  }
}
