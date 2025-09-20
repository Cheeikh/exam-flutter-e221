import 'dart:convert';
import '../models/product.dart';
import '../widgets/image_picker_widget.dart';
import 'api_client.dart';
import 'image_upload_service.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  final ApiClient _apiClient = ApiClient();
  final ImageUploadService _imageUploadService = ImageUploadService();

  // Initialiser le service
  Future<void> initialize() async {
    await _apiClient.initialize();
    await _imageUploadService.initialize();
  }

  // Récupérer tous les produits avec pagination et filtres
  Future<List<Product>> getAllProducts({
    int page = 1,
    int limit = 10,
    String? categorie,
    String? search,
    double? prixMin,
    double? prixMax,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (categorie != null && categorie.isNotEmpty) {
        queryParams['categorie'] = categorie;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (prixMin != null) {
        queryParams['prixMin'] = prixMin.toString();
      }
      if (prixMax != null) {
        queryParams['prixMax'] = prixMax.toString();
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await _apiClient.get('products?$queryString');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Vérifier si la réponse contient les données
        if (responseData['success'] == true && responseData['data'] != null) {
          final productsData = responseData['data'] as List<dynamic>;
          
          return productsData
              .map((productJson) => Product.fromJson(productJson as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('Réponse API invalide: ${responseData['message'] ?? 'Données manquantes'}');
        }
      } else {
        throw Exception('Erreur lors du chargement des produits: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer un produit par ID
  Future<Product?> getProductById(String id) async {
    try {
      final response = await _apiClient.get('products/$id');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final productData = responseData['data'] as Map<String, dynamic>;
          return Product.fromJson(productData);
        } else {
          throw Exception('Réponse API invalide: ${responseData['message'] ?? 'Données manquantes'}');
        }
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Erreur lors de la récupération du produit: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Créer un nouveau produit
  Future<Product> createProduct(Product product) async {
    try {
      final response = await _apiClient.post(
        'products',
        body: {
          'nom': product.nom,
          'description': product.description,
          'prix': product.prix,
          'categorie': product.categorie,
          'stock': product.stock,
          // Note: Les images nécessiteraient un upload multipart/form-data
          // Pour l'instant, on les ignore
        },
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final productData = responseData['data'] as Map<String, dynamic>;
        return Product.fromJson(productData);
      } else {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        throw Exception(responseData['message'] ?? 'Erreur lors de la création du produit');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Créer un produit simple (test de connectivité)
  Future<Product> createSimpleProduct({
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
  }) async {
    try {
      // S'assurer que l'API client est initialisé
      await _apiClient.initialize();
      
      // Vérifier que le token est présent
      if (!_apiClient.isAuthenticated) {
        throw Exception('Token d\'authentification manquant. Veuillez vous reconnecter.');
      }
      
      final response = await _apiClient.post(
        'products',
        body: {
          'nom': nom,
          'description': description,
          'prix': prix,
          'categorie': categorie,
          if (stock != null) 'stock': stock,
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Response body isEmpty: ${response.body.isEmpty}');

      if (response.statusCode == 201) {
        if (response.body.isEmpty) {
          throw Exception('Réponse vide du serveur');
        }
        
        try {
          final responseData = jsonDecode(response.body) as Map<String, dynamic>;
          print('Response data: $responseData');
          
          if (responseData['data'] == null) {
            throw Exception('Données du produit manquantes dans la réponse');
          }
          
          final productData = responseData['data'] as Map<String, dynamic>;
          return Product.fromJson(productData);
        } catch (e) {
          print('Erreur lors du parsing JSON: $e');
          throw Exception('Erreur lors du parsing de la réponse: $e');
        }
      } else {
        if (response.body.isEmpty) {
          throw Exception('Erreur ${response.statusCode}: Réponse vide du serveur');
        }
        
        try {
          final responseData = jsonDecode(response.body) as Map<String, dynamic>;
          throw Exception(responseData['message'] ?? 'Erreur lors de la création du produit');
        } catch (e) {
          print('Erreur lors du parsing JSON de l\'erreur: $e');
          throw Exception('Erreur ${response.statusCode}: ${response.body}');
        }
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Créer un nouveau produit avec images
  Future<Product> createProductWithImages({
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    try {
      // Essayer d'abord avec les images
      if (imageFiles != null && imageFiles.isNotEmpty) {
        try {
          final responseData = await _imageUploadService.createProductWithImages(
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            stock: stock,
            imageFiles: imageFiles,
          );

          if (responseData['data'] == null) {
            throw Exception('Données du produit manquantes dans la réponse');
          }
          
          final productData = responseData['data'] as Map<String, dynamic>;
          return Product.fromJson(productData);
        } catch (e) {
          print('Erreur avec images, tentative sans images: $e');
          // Si l'upload avec images échoue, essayer sans images
          final responseData = await _imageUploadService.createProductWithoutImages(
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            stock: stock,
          );

          if (responseData['data'] == null) {
            throw Exception('Données du produit manquantes dans la réponse');
          }
          
          final productData = responseData['data'] as Map<String, dynamic>;
          return Product.fromJson(productData);
        }
      } else {
        // Pas d'images, créer directement
        final responseData = await _imageUploadService.createProductWithoutImages(
          nom: nom,
          description: description,
          prix: prix,
          categorie: categorie,
          stock: stock,
        );

        if (responseData['data'] == null) {
          throw Exception('Données du produit manquantes dans la réponse');
        }
        
        final productData = responseData['data'] as Map<String, dynamic>;
        return Product.fromJson(productData);
      }
    } catch (e) {
      throw Exception('Erreur lors de la création du produit avec images: $e');
    }
  }

  // Mettre à jour un produit
  Future<Product?> updateProduct(Product product) async {
    try {
      final response = await _apiClient.put(
        'products/${product.id}',
        body: {
          'nom': product.nom,
          'description': product.description,
          'prix': product.prix,
          'categorie': product.categorie,
          'stock': product.stock,
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final productData = responseData['data'] as Map<String, dynamic>;
        return Product.fromJson(productData);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour du produit');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Mettre à jour un produit avec images
  Future<Product?> updateProductWithImages({
    required String productId,
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    try {
      final responseData = await _imageUploadService.updateProductWithImages(
        productId: productId,
        nom: nom,
        description: description,
        prix: prix,
        categorie: categorie,
        stock: stock,
        imageFiles: imageFiles,
      );

      final productData = responseData['data'] as Map<String, dynamic>;
      return Product.fromJson(productData);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du produit avec images: $e');
    }
  }

  // Vérifier si l'utilisateur peut supprimer un produit
  Future<bool> canDeleteProduct(String productId, String userId) async {
    try {
      final product = await getProductById(productId);
      if (product == null) return false;
      return product.proprietaire == userId;
    } catch (e) {
      return false;
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(String id) async {
    try {
      final response = await _apiClient.delete('products/$id');

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 403) {
        throw Exception('Vous n\'avez pas les permissions pour supprimer ce produit');
      } else if (response.statusCode == 404) {
        return false;
      } else {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final message = responseData['message'] as String? ?? 'Erreur lors de la suppression du produit';
        throw Exception('$message (${response.statusCode})');
      }
    } catch (e) {
      if (e.toString().contains('Erreur de connexion')) {
        rethrow;
      }
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Rechercher des produits
  Future<List<Product>> searchProducts(String query) async {
    if (query.isEmpty) {
      return getAllProducts();
    }
    return getAllProducts(search: query);
  }

  // Récupérer les produits par catégorie
  Future<List<Product>> getProductsByCategory(String category) async {
    return getAllProducts(categorie: category);
  }

  // Cette méthode n'est plus nécessaire car les catégories sont maintenant statiques

  // Récupérer les produits de l'utilisateur connecté
  Future<List<Product>> getUserProducts({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await _apiClient.get('products/user/me?$queryString');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Vérifier si la réponse contient les données
        if (responseData['success'] == true && responseData['data'] != null) {
          final productsData = responseData['data'] as List<dynamic>;
          
          return productsData
              .map((productJson) => Product.fromJson(productJson as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('Réponse API invalide: ${responseData['message'] ?? 'Données manquantes'}');
        }
      } else {
        throw Exception('Erreur lors du chargement des produits utilisateur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}
