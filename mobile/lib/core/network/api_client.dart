import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../constants/api_endpoints.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(client: http.Client());
});

class ApiClient {
  final http.Client _client;

  ApiClient({required http.Client client}) : _client = client;

  static const Duration _timeoutDuration = Duration(seconds: 20);

  Map<String, String> get _defaultHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _buildUri(
    String endpoint,
    Map<String, String>? queryParameters,
  ) {
    final String url;

    if (endpoint.startsWith('http://') || endpoint.startsWith('https://')) {
      url = endpoint;
    } else {
      url = '${ApiEndpoints.baseUrl}$endpoint';
    }

    var uri = Uri.parse(url);

    if (queryParameters != null && queryParameters.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParameters);
    }

    return uri;
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParameters);

      final response = await _client
          .get(
            uri,
            headers: {
              ..._defaultHeaders,
              if (headers != null) ...headers,
            },
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw Exception(
        'Gagal menghubungi server. Pastikan backend aktif dan URL benar. Detail: $e',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Response server bukan JSON yang valid. Detail: $e',
      );
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = _buildUri(endpoint, null);

      final response = await _client
          .post(
            uri,
            headers: {
              ..._defaultHeaders,
              if (headers != null) ...headers,
            },
            body: jsonEncode(body),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw Exception(
        'Gagal menghubungi server. Pastikan backend aktif dan URL benar. Detail: $e',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Response server bukan JSON yang valid. Detail: $e',
      );
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  Future<dynamic> put(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = _buildUri(endpoint, null);

      final response = await _client
          .put(
            uri,
            headers: {
              ..._defaultHeaders,
              if (headers != null) ...headers,
            },
            body: jsonEncode(body),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw Exception(
        'Gagal menghubungi server. Pastikan backend aktif dan URL benar. Detail: $e',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Response server bukan JSON yang valid. Detail: $e',
      );
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = _buildUri(endpoint, null);

      final response = await _client
          .delete(
            uri,
            headers: {
              ..._defaultHeaders,
              if (headers != null) ...headers,
            },
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw Exception(
        'Gagal menghubungi server. Pastikan backend aktif dan URL benar. Detail: $e',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Response server bukan JSON yang valid. Detail: $e',
      );
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final dynamic decodedJson = _safeJsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodedJson;
    }

    final String errorMessage = _extractErrorMessage(decodedJson);

    throw Exception(
      '$errorMessage | Status code: ${response.statusCode}',
    );
  }

  dynamic _safeJsonDecode(String body) {
    if (body.trim().isEmpty) {
      return {};
    }

    try {
      return jsonDecode(body);
    } catch (_) {
      throw FormatException(
        'Server mengembalikan response non-JSON: $body',
      );
    }
  }

  String _extractErrorMessage(dynamic decodedJson) {
    if (decodedJson is Map<String, dynamic>) {
      return decodedJson['message']?.toString() ??
          decodedJson['error']?.toString() ??
          decodedJson['messages']?.toString() ??
          'Terjadi kesalahan tidak dikenal dari server';
    }

    if (decodedJson is List) {
      return decodedJson.toString();
    }

    return decodedJson?.toString() ?? 'Terjadi kesalahan tidak dikenal';
  }
}