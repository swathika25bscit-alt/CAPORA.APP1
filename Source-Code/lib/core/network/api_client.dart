import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  String baseUrl;
  final http.Client _client;
  final ValueNotifier<bool> isOnline = ValueNotifier<bool>(true);

  ApiClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<bool> checkHealth() async {
    try {
      final response = await _client
          .get(_uri('/health'))
          .timeout(const Duration(seconds: 4));
      final ok = response.statusCode >= 200 && response.statusCode < 300;
      isOnline.value = ok;
      return ok;
    } catch (_) {
      isOnline.value = false;
      return false;
    }
  }

  Future<dynamic> get(String path) async {
    try {
      final response =
          await _client.get(_uri(path)).timeout(const Duration(seconds: 8));
      isOnline.value = true;
      return _decode(response);
    } catch (e) {
      if (e is! ApiException) isOnline.value = false;
      rethrow;
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .post(
            _uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      isOnline.value = true;
      return _decode(response);
    } catch (e) {
      if (e is! ApiException) isOnline.value = false;
      rethrow;
    }
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .put(
            _uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      isOnline.value = true;
      return _decode(response);
    } catch (e) {
      if (e is! ApiException) isOnline.value = false;
      rethrow;
    }
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .patch(
            _uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      isOnline.value = true;
      return _decode(response);
    } catch (e) {
      if (e is! ApiException) isOnline.value = false;
      rethrow;
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response =
          await _client.delete(_uri(path)).timeout(const Duration(seconds: 8));
      isOnline.value = true;
      return _decode(response);
    } catch (e) {
      if (e is! ApiException) isOnline.value = false;
      rethrow;
    }
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    throw ApiException(response.statusCode, response.body);
  }

  void dispose() {
    isOnline.dispose();
    _client.close();
  }
}
