import 'package:get/get.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/image_picker_widget.dart';
import '../config/categories_config.dart';
import 'auth_controller.dart';

class ProductController extends GetxController {
  final ProductService _productService = ProductService();
  
  // État réactif
  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> userProducts = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingUserProducts = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = ''.obs;
  final RxList<String> categories = <String>[].obs;
  
  // Gestion des erreurs
  final RxString errorMessage = ''.obs;
  final RxString userProductsErrorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialiser les catégories statiques
    categories.assignAll(CategoriesConfig.getAllCategories());
    loadProducts();
    loadUserProducts();
  }

  // Charger tous les produits
  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final productsList = await _productService.getAllProducts();
      products.assignAll(productsList);
      
      // Les catégories sont maintenant statiques, pas besoin de les extraire
    } catch (e) {
      errorMessage.value = 'Erreur lors du chargement des produits: $e';
    } finally {
      isLoading.value = false;
    }
  }


  // Rechercher des produits
  Future<void> searchProducts(String query) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      searchQuery.value = query;
      
      final searchResults = await _productService.searchProducts(query);
      products.assignAll(searchResults);
    } catch (e) {
      errorMessage.value = 'Erreur lors de la recherche: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Filtrer par catégorie
  Future<void> filterByCategory(String category) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      selectedCategory.value = category;
      
      if (category.isEmpty) {
        await loadProducts();
      } else {
        final filteredProducts = await _productService.getProductsByCategory(category);
        products.assignAll(filteredProducts);
      }
    } catch (e) {
      errorMessage.value = 'Erreur lors du filtrage: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Créer un nouveau produit
  Future<bool> createProduct(Product product) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final newProduct = await _productService.createProduct(product);
      products.add(newProduct);
      addUserProduct(newProduct);
      // Pas besoin de mettre à jour les catégories car elles sont statiques
      return true;
    } catch (e) {
      errorMessage.value = 'Erreur lors de la création du produit: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Mettre à jour un produit
  Future<bool> updateProduct(Product product) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final updatedProduct = await _productService.updateProduct(product);
      if (updatedProduct != null) {
        final index = products.indexWhere((p) => p.id == product.id);
        if (index != -1) {
          products[index] = updatedProduct;
        }
        return true;
      }
      return false;
    } catch (e) {
      errorMessage.value = 'Erreur lors de la mise à jour du produit: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(String productId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Vérifier si l'utilisateur peut supprimer ce produit
      final authController = Get.find<AuthController>();
      final currentUserId = authController.currentUser.value?.id;
      
      if (currentUserId == null) {
        errorMessage.value = 'Utilisateur non authentifié';
        return false;
      }
      
      // Vérifier les permissions côté client
      final canDelete = await _productService.canDeleteProduct(productId, currentUserId);
      if (!canDelete) {
        errorMessage.value = 'Vous n\'avez pas les permissions pour supprimer ce produit';
        return false;
      }
      
      final success = await _productService.deleteProduct(productId);
      if (success) {
        products.removeWhere((product) => product.id == productId);
        removeUserProduct(productId);
        Get.snackbar(
          'Succès',
          'Produit supprimé avec succès',
          snackPosition: SnackPosition.TOP,
        );
      }
      return success;
    } catch (e) {
      errorMessage.value = 'Erreur lors de la suppression du produit: $e';
      Get.snackbar(
        'Erreur',
        'Erreur lors de la suppression du produit: $e',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Obtenir un produit par ID
  Product? getProductById(String id) {
    try {
      return products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Réinitialiser les filtres
  void resetFilters() {
    searchQuery.value = '';
    selectedCategory.value = '';
    loadProducts();
  }

  // Vérifier si un produit est en stock
  bool isInStock(Product product) {
    return (product.stock ?? 0) > 0;
  }

  // Obtenir le prix formaté
  String getFormattedPrice(Product product) {
    return '${product.prix.toStringAsFixed(2)} €';
  }

  // Obtenir le statut du stock
  String getStockStatus(Product product) {
    final stock = product.stock ?? 0;
    if (stock == 0) {
      return 'Rupture de stock';
    } else if (stock < 10) {
      return 'Stock faible';
    } else {
      return 'En stock';
    }
  }

  // Créer un produit avec images
  Future<bool> createProductWithImages({
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Vérifier l'authentification
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        errorMessage.value = 'Vous devez être connecté pour créer un produit';
        Get.snackbar(
          'Erreur',
          'Vous devez être connecté pour créer un produit',
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }
      
      Product newProduct;
      
      // Essayer d'abord avec les images
      print('Images reçues dans le controller: ${imageFiles?.length ?? 0}');
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (int i = 0; i < imageFiles.length; i++) {
          final image = imageFiles[i];
          print('Image $i: ${image.name}, taille: ${image.size}, bytes: ${image.bytes != null}, path: ${image.path.isNotEmpty}');
        }
        
        try {
          newProduct = await _productService.createProductWithImages(
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            stock: stock,
            imageFiles: imageFiles,
          );
        } catch (e) {
          print('Erreur avec images, création sans images: $e');
          // Fallback: créer sans images
          newProduct = await _productService.createSimpleProduct(
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            stock: stock,
          );
        }
      } else {
        // Pas d'images, créer directement
        newProduct = await _productService.createSimpleProduct(
          nom: nom,
          description: description,
          prix: prix,
          categorie: categorie,
          stock: stock,
        );
      }
      
      products.add(newProduct);
      addUserProduct(newProduct);
      // Pas besoin de mettre à jour les catégories car elles sont statiques
      
      Get.snackbar(
        'Succès',
        'Produit créé avec succès',
        snackPosition: SnackPosition.TOP,
      );
      
      return true;
    } catch (e) {
      errorMessage.value = 'Erreur lors de la création du produit: $e';
      Get.snackbar(
        'Erreur',
        'Erreur lors de la création du produit: $e',
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Mettre à jour un produit avec images
  Future<bool> updateProductWithImages({
    required String productId,
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final updatedProduct = await _productService.updateProductWithImages(
        productId: productId,
        nom: nom,
        description: description,
        prix: prix,
        categorie: categorie,
        stock: stock,
        imageFiles: imageFiles,
      );
      
      if (updatedProduct != null) {
        final index = products.indexWhere((p) => p.id == productId);
        if (index != -1) {
          products[index] = updatedProduct;
        }
        updateUserProduct(updatedProduct);
        return true;
      }
      return false;
    } catch (e) {
      errorMessage.value = 'Erreur lors de la mise à jour du produit: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Charger les produits de l'utilisateur connecté
  Future<void> loadUserProducts({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      isLoadingUserProducts.value = true;
      userProductsErrorMessage.value = '';
      
      final userProductsList = await _productService.getUserProducts(
        page: page,
        limit: limit,
      );
      userProducts.assignAll(userProductsList);
    } catch (e) {
      userProductsErrorMessage.value = 'Erreur lors du chargement de vos produits: $e';
    } finally {
      isLoadingUserProducts.value = false;
    }
  }

  // Rafraîchir les produits de l'utilisateur
  Future<void> refreshUserProducts() async {
    await loadUserProducts();
  }

  // Obtenir un produit utilisateur par ID
  Product? getUserProductById(String id) {
    try {
      return userProducts.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Supprimer un produit de la liste utilisateur
  void removeUserProduct(String productId) {
    userProducts.removeWhere((product) => product.id == productId);
  }

  // Ajouter un produit à la liste utilisateur (après création)
  void addUserProduct(Product product) {
    userProducts.add(product);
  }

  // Mettre à jour un produit dans la liste utilisateur
  void updateUserProduct(Product product) {
    final index = userProducts.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      userProducts[index] = product;
    }
  }

  // Obtenir le nombre de produits de l'utilisateur
  int get userProductsCount => userProducts.length;

  // Vérifier si l'utilisateur a des produits
  bool get hasUserProducts => userProducts.isNotEmpty;

  // Vérifier si un produit appartient à l'utilisateur connecté
  bool isProductOwner(Product product) {
    final authController = Get.find<AuthController>();
    final currentUserId = authController.currentUser.value?.id;
    return currentUserId != null && product.proprietaire == currentUserId;
  }

  // Obtenir les catégories statiques
  List<String> getStaticCategories() {
    return CategoriesConfig.getAllCategories();
  }

  // Vérifier si une catégorie est valide
  bool isValidCategory(String category) {
    return CategoriesConfig.isValidCategory(category);
  }
}
