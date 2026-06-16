// lib/data/remote/api_service.dart
// Serviço HTTP para futura integração com Node.js + PostgreSQL.
// Configure BASE_URL com o endereço do seu servidor quando disponível.

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  // Substitua pela URL do seu servidor backend
  static const String _baseUrl = 'https://api.sua-igreja.com/v1';
  static const Duration _timeout = Duration(seconds: 15);

  final FlutterSecureStorage _secureStorage;
  final http.Client _client;

  ApiService({
    FlutterSecureStorage? secureStorage,
    http.Client? client,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _client = client ?? http.Client();

  // ── Headers padrão ────────────────────────────────────────────────────────

  Future<Map<String, String>> _getHeaders() async {
    final token = await _secureStorage.read(key: 'session_token');
    return {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.acceptHeader: 'application/json',
      if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
    };
  }

  // ── GET ───────────────────────────────────────────────────────────────────

  Future<dynamic> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await _client
          .get(Uri.parse('$_baseUrl$endpoint'), headers: headers)
          .timeout(_timeout);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(0, 'Sem conexão com a internet.');
    } on HttpException catch (e) {
      throw ApiException(0, 'Erro HTTP: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  // ── POST ──────────────────────────────────────────────────────────────────

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final headers = await _getHeaders();
      final response = await _client
          .post(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(0, 'Sem conexão com a internet.');
    }
  }

  // ── PUT ───────────────────────────────────────────────────────────────────

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final headers = await _getHeaders();
      final response = await _client
          .put(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(0, 'Sem conexão com a internet.');
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────

  Future<dynamic> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await _client
          .delete(Uri.parse('$_baseUrl$endpoint'), headers: headers)
          .timeout(_timeout);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException(0, 'Sem conexão com a internet.');
    }
  }

  // ── Tratamento de resposta ────────────────────────────────────────────────

  dynamic _handleResponse(http.Response response) {
    final body = jsonDecode(utf8.decode(response.bodyBytes));

    switch (response.statusCode) {
      case 200:
      case 201:
        return body;
      case 400:
        throw ApiException(400, body['message'] ?? 'Requisição inválida.');
      case 401:
        throw ApiException(401, 'Sessão expirada. Faça login novamente.');
      case 403:
        throw ApiException(403, 'Acesso negado.');
      case 404:
        throw ApiException(404, 'Recurso não encontrado.');
      case 409:
        throw ApiException(409, body['message'] ?? 'Conflito de dados.');
      case 422:
        throw ApiException(422, body['message'] ?? 'Dados inválidos.');
      case 500:
        throw ApiException(500, 'Erro interno do servidor.');
      default:
        throw ApiException(
            response.statusCode, 'Erro desconhecido: ${response.statusCode}');
    }
  }

  void dispose() => _client.close();
}
