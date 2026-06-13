import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/app_notification.dart';
import '../models/book.dart';
import '../models/loan.dart';
import 'api_config.dart';

class ApiService {
  static const Duration _requestTimeout = Duration(seconds: 20);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(ApiConfig.baseUrl);
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.port,
      path: '${base.path}$path',
      queryParameters: query,
    );
  }

  Future<List<Book>> fetchBooks() async {
    final json = await _getJson(_uri('/books'));
    if (json is! List) throw const FormatException('Expected a JSON array');
    return json.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Book>> searchBooks(String query) async {
    final q = query.trim();
    final json = await _getJson(_uri('/books', {'q': q}));
    if (json is! List) throw const FormatException('Expected a JSON array');
    return json.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Book> fetchBookById(String id) async {
    final json = await _getJson(_uri('/books/$id'));
    if (json is! Map) throw const FormatException('Expected a JSON object');
    return Book.fromJson(json.cast<String, dynamic>());
  }

  Future<List<Loan>> fetchLoans() async {
    final json = await _getJson(_uri('/me/loans'));
    if (json is! List) throw const FormatException('Expected a JSON array');
    return json.map((e) => Loan.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AppNotification>> fetchNotifications() async {
    final json = await _getJson(_uri('/me/notifications'));
    if (json is! List) throw const FormatException('Expected a JSON array');
    return json
        .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Object?> _getJson(Uri uri) async {
    try {
      if (kDebugMode) {
        debugPrint('API requested path: ${uri.path}');
      }

      final res = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(_requestTimeout);

      if (kDebugMode) {
        debugPrint('API response status code: ${res.statusCode}');
      }

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw BackendHttpException(res.statusCode);
      }

      return jsonDecode(res.body) as Object?;
    } on TimeoutException catch (err) {
      if (kDebugMode) {
        debugPrint('API caught error: $err');
      }
      throw const KohaSearchTimeoutException();
    } on SocketException catch (err) {
      if (kDebugMode) {
        debugPrint('API caught error: $err');
      }
      throw const BackendUnreachableException();
    } catch (err) {
      if (kDebugMode) {
        debugPrint('API caught error: $err');
      }
      rethrow;
    }
  }
}

class BackendUnreachableException implements Exception {
  const BackendUnreachableException();
}

class KohaSearchTimeoutException implements Exception {
  const KohaSearchTimeoutException();
}

class BackendHttpException implements Exception {
  final int statusCode;

  const BackendHttpException(this.statusCode);
}
