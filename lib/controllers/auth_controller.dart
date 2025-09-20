import 'package:get/get.dart';
import '../models/user.dart';
import '../models/auth_request.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  
  // État réactif
  final RxBool isLoading = false.obs;
  final RxBool isAuthenticated = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initializeAuth();
  }

  // Initialiser l'authentification
  Future<void> initializeAuth() async {
    try {
      await _authService.initialize();
      isAuthenticated.value = _authService.isAuthenticated;
      
      if (isAuthenticated.value) {
        await loadUserProfile();
      }
    } catch (e) {
      errorMessage.value = 'Erreur lors de l\'initialisation: $e';
    }
  }

  // Inscription
  Future<bool> register(RegisterRequest request) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final response = await _authService.register(request);
      
      if (response.success) {
        isAuthenticated.value = true;
        currentUser.value = response.user;
        Get.snackbar(
          'Succès',
          response.message,
          snackPosition: SnackPosition.TOP,
        );
        return true;
      } else {
        errorMessage.value = response.message;
        Get.snackbar(
          'Erreur',
          response.message,
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Erreur lors de l\'inscription: $e';
      Get.snackbar(
        'Erreur',
        'Erreur lors de l\'inscription: $e',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Connexion
  Future<bool> login(LoginRequest request) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final response = await _authService.login(request);
      
      if (response.success) {
        isAuthenticated.value = true;
        currentUser.value = response.user;
        Get.snackbar(
          'Succès',
          response.message,
          snackPosition: SnackPosition.TOP,
        );
        return true;
      } else {
        errorMessage.value = response.message;
        Get.snackbar(
          'Erreur',
          response.message,
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Erreur lors de la connexion: $e';
      Get.snackbar(
        'Erreur',
        'Erreur lors de la connexion: $e',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Charger le profil utilisateur
  Future<void> loadUserProfile() async {
    try {
      final response = await _authService.getProfile();
      
      if (response.success) {
        currentUser.value = response.user;
      } else {
        // Si le profil ne peut pas être chargé, déconnecter l'utilisateur
        await logout();
      }
    } catch (e) {
      errorMessage.value = 'Erreur lors du chargement du profil: $e';
      await logout();
    }
  }

  // Déconnexion
  Future<void> logout() async {
    try {
      await _authService.logout();
      isAuthenticated.value = false;
      currentUser.value = null;
      errorMessage.value = '';
      
      Get.snackbar(
        'Déconnexion',
        'Vous avez été déconnecté avec succès',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      errorMessage.value = 'Erreur lors de la déconnexion: $e';
    }
  }

  // Effacer les messages d'erreur
  void clearError() {
    errorMessage.value = '';
  }
}
