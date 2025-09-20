import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiClient {
  static const String baseUrl = AppConfig.apiUrl;
  static const Duration timeout = Duration(seconds: 30);

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String? _token;

  // Initialiser le token depuis le stockage local
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Sauvegarder le token
  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Supprimer le token
  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Obtenir les headers avec authentification
  Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Méthode GET
  Future<http.Response> get(String endpoint, {bool includeAuth = true}) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http
        .get(url, headers: _getHeaders(includeAuth: includeAuth))
        .timeout(timeout);
    return response;
  }

  // Méthode POST
  Future<http.Response> post(
    String endpoint, {
    Object? body,
    bool includeAuth = true,
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http
        .post(
          url,
          headers: _getHeaders(includeAuth: includeAuth),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(timeout);
    return response;
  }

  // Méthode PUT
  Future<http.Response> put(
    String endpoint, {
    Object? body,
    bool includeAuth = true,
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http
        .put(
          url,
          headers: _getHeaders(includeAuth: includeAuth),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(timeout);
    return response;
  }

  // Méthode DELETE
  Future<http.Response> delete(String endpoint, {bool includeAuth = true}) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http
        .delete(url, headers: _getHeaders(includeAuth: includeAuth))
        .timeout(timeout);
    return response;
  }

  // Vérifier si l'utilisateur est authentifié
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  // Obtenir le token actuel
  String? get token => _token;

  // Vérifier si le token est valide (non null et non vide)
  bool get hasValidToken => _token != null && _token!.isNotEmpty;
}
