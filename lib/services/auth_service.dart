import 'dart:convert';
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import 'api_client.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();

  // Initialiser le service
  Future<void> initialize() async {
    await _apiClient.initialize();
  }

  // Inscription d'un nouvel utilisateur
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _apiClient.post(
        'auth/register',
        body: request.toJson(),
        includeAuth: false,
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(responseData);
        
        // Sauvegarder le token si présent
        if (authResponse.token != null) {
          await _apiClient.saveToken(authResponse.token!);
        }
        
        return authResponse;
      } else {
        return AuthResponse(
          success: false,
          message: responseData['message'] as String? ?? 'Erreur lors de l\'inscription',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }

  // Connexion d'un utilisateur
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _apiClient.post(
        'auth/login',
        body: request.toJson(),
        includeAuth: false,
      );

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(responseData);
        
        // Sauvegarder le token si présent
        if (authResponse.token != null) {
          await _apiClient.saveToken(authResponse.token!);
        }
        
        return authResponse;
      } else {
        return AuthResponse(
          success: false,
          message: responseData['message'] as String? ?? 'Erreur lors de la connexion',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }

  // Obtenir le profil de l'utilisateur connecté
  Future<AuthResponse> getProfile() async {
    try {
      final response = await _apiClient.get('auth/profile');

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return AuthResponse.fromJson(responseData);
      } else {
        return AuthResponse(
          success: false,
          message: responseData['message'] as String? ?? 'Erreur lors de la récupération du profil',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }

  // Déconnexion
  Future<void> logout() async {
    await _apiClient.clearToken();
  }

  // Vérifier si l'utilisateur est connecté
  bool get isAuthenticated => _apiClient.isAuthenticated;

  // Obtenir le token actuel
  String? get token => _apiClient.token;
}
