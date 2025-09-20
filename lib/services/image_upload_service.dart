import 'dart:async';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'api_client.dart';
import '../config/app_config.dart';
import '../widgets/image_picker_widget.dart';

class ImageUploadService {
  static final ImageUploadService _instance = ImageUploadService._internal();
  factory ImageUploadService() => _instance;
  ImageUploadService._internal();

  final ApiClient _apiClient = ApiClient();
  Dio? _dio;
  String? _token;

  // Initialiser le service
  Future<void> initialize() async {
    if (_dio != null) return; // Éviter la double initialisation
    
    try {
      // Initialiser l'API client pour récupérer le token
      await _apiClient.initialize();
      _token = _apiClient.token;
      
      _dio = Dio();
      
      // Configuration des timeouts
      _dio!.options.connectTimeout = const Duration(seconds: 30);
      _dio!.options.receiveTimeout = const Duration(seconds: 30);
      _dio!.options.sendTimeout = const Duration(seconds: 30);
      
      // Configuration des intercepteurs
      _dio!.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Mettre à jour le token avant chaque requête
          await updateToken();
          
          // Ajouter le token d'authentification
          if (_token != null && _token!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_token';
            print('Token ajouté à la requête: $_token');
          } else {
            print('Aucun token disponible pour la requête');
          }
          handler.next(options);
        },
        onError: (error, handler) {
          // Log error in debug mode only
          assert(() {
            print('Erreur Dio: ${error.message}');
            print('Status Code: ${error.response?.statusCode}');
            print('Response Data: ${error.response?.data}');
            return true;
          }());
          handler.next(error);
        },
      ));
    } catch (e) {
      throw Exception('Erreur lors de l\'initialisation du service d\'images: $e');
    }
  }

  // Upload d'images pour un produit
  Future<List<String>> uploadProductImages(List<PlatformFile> imageFiles) async {
    if (_dio == null) {
      await initialize();
    }
    
    try {
      final formData = FormData();
      
      for (int i = 0; i < imageFiles.length; i++) {
        final platformFile = imageFiles[i];
        final fileName = 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        
        if (kIsWeb) {
          // Sur le web, utiliser les bytes directement
          if (platformFile.bytes != null) {
            formData.files.add(MapEntry(
              'images',
              MultipartFile.fromBytes(
                platformFile.bytes!,
                filename: fileName,
              ),
            ));
          }
        } else {
          // Sur mobile, utiliser le chemin du fichier
          formData.files.add(MapEntry(
            'images',
            await MultipartFile.fromFile(
              platformFile.path,
              filename: fileName,
            ),
          ));
        }
      }

          final response = await _dio!.post(
            '${AppConfig.apiUrl}/upload/images',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final uploadedImages = responseData['data'] as List<dynamic>;
        
        return uploadedImages
            .map((image) => image['url'] as String)
            .toList();
      } else {
        throw Exception('Erreur lors de l\'upload des images: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion lors de l\'upload: $e');
    }
  }

  // Créer un produit avec images (méthode alternative si images échouent)
  Future<Map<String, dynamic>> createProductWithoutImages({
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
  }) async {
    if (_dio == null) {
      await initialize();
    }
    
    // Mettre à jour le token avant la requête
    await updateToken();
    
    if (_token == null || _token!.isEmpty) {
      throw Exception('Token d\'authentification manquant. Veuillez vous reconnecter.');
    }
    
    try {
      final formData = FormData();
      
      // Ajouter seulement les données du produit (sans images)
      formData.fields.addAll([
        MapEntry('nom', nom),
        MapEntry('description', description),
        MapEntry('prix', prix.toString()),
        MapEntry('categorie', categorie),
        if (stock != null) MapEntry('stock', stock.toString()),
      ]);

      final response = await _dio!.post(
        '${AppConfig.apiUrl}/products',
        data: formData,
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Erreur lors de la création du produit: ${response.statusCode} - ${response.data}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion lors de la création: $e');
    }
  }

  // Créer un produit avec images
  Future<Map<String, dynamic>> createProductWithImages({
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    print('=== DÉBUT createProductWithImages ===');
    print('Images reçues: ${imageFiles?.length ?? 0}');
    
    if (_dio == null) {
      print('Initialisation du service Dio...');
      await initialize();
    }
    
    // Mettre à jour le token avant la requête
    await updateToken();
    
    if (_token == null || _token!.isEmpty) {
      throw Exception('Token d\'authentification manquant. Veuillez vous reconnecter.');
    }
    
    print('Service initialisé, token présent: ${_token != null}');
    
    try {
      final formData = FormData();
      
      // Ajouter les données du produit
      formData.fields.addAll([
        MapEntry('nom', nom),
        MapEntry('description', description),
        MapEntry('prix', prix.toString()),
        MapEntry('categorie', categorie),
        if (stock != null) MapEntry('stock', stock.toString()),
      ]);

      // Ajouter les images si présentes
      print('Nombre d\'images à uploader: ${imageFiles?.length ?? 0}');
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (int i = 0; i < imageFiles.length; i++) {
          final platformFile = imageFiles[i];
          print('Traitement de l\'image $i: ${platformFile.name}');
          print('Taille de l\'image: ${platformFile.size} bytes');
          print('Bytes disponibles: ${platformFile.bytes != null}');
          print('Chemin disponible: ${platformFile.path.isNotEmpty}');
          
          // Déterminer l'extension du fichier
          String extension = 'jpg';
          if (platformFile.name.contains('.')) {
            extension = platformFile.name.split('.').last.toLowerCase();
          }
          
          final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}_$i.$extension';
          print('Nom de fichier généré: $fileName');
          
          if (kIsWeb) {
            // Sur le web, utiliser les bytes directement
            if (platformFile.bytes != null) {
              print('Ajout de l\'image web avec ${platformFile.bytes!.length} bytes');
              try {
                // Essayer d'abord avec fromBytes
                final multipartFile = MultipartFile.fromBytes(
                  platformFile.bytes!,
                  filename: fileName,
                );
                print('MultipartFile créé avec succès: ${multipartFile.filename}');
                formData.files.add(MapEntry(
                  'images',
                  multipartFile,
                ));
              } catch (e) {
                print('Erreur avec fromBytes: $e');
                // Essayer avec fromStream comme alternative
                try {
                  final stream = Stream.fromIterable([platformFile.bytes!]);
                  final multipartFile = MultipartFile.fromStream(
                    () => stream,
                    platformFile.bytes!.length,
                    filename: fileName,
                  );
                  print('MultipartFile créé avec fromStream: ${multipartFile.filename}');
                  formData.files.add(MapEntry(
                    'images',
                    multipartFile,
                  ));
                } catch (e2) {
                  print('Erreur avec fromStream: $e2');
                  // Dernière tentative avec contentType explicite
                  final multipartFile = MultipartFile.fromBytes(
                    platformFile.bytes!,
                    filename: fileName,
                    contentType: DioMediaType('image', 'jpeg'),
                  );
                  formData.files.add(MapEntry(
                    'images',
                    multipartFile,
                  ));
                }
              }
            } else {
              print('Erreur: Bytes manquants pour l\'image web');
            }
          } else {
            // Sur mobile, utiliser le chemin du fichier
            if (platformFile.path.isNotEmpty) {
              print('Ajout de l\'image mobile depuis le chemin: ${platformFile.path}');
              formData.files.add(MapEntry(
                'images',
                await MultipartFile.fromFile(
                  platformFile.path,
                  filename: fileName,
                ),
              ));
            } else {
              print('Erreur: Chemin manquant pour l\'image mobile');
            }
          }
        }
      } else {
        print('Aucune image à uploader');
      }
      
      print('Nombre total de fichiers dans FormData: ${formData.files.length}');
      print('Champs dans FormData: ${formData.fields.map((e) => '${e.key}: ${e.value}').join(', ')}');
      
      // Log détaillé des fichiers
      for (int i = 0; i < formData.files.length; i++) {
        final fileEntry = formData.files[i];
        final multipartFile = fileEntry.value;
        print('Fichier $i: clé="${fileEntry.key}", nom="${multipartFile.filename}", taille=${multipartFile.length}');
      }

      print('Envoi de la requête vers: ${AppConfig.apiUrl}/products');
      print('Headers de la requête: Accept=application/json (Content-Type géré automatiquement par Dio)');
      
      try {
        final response = await _dio!.post(
        '${AppConfig.apiUrl}/products',
        data: formData,
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      
      print('Requête envoyée avec succès');
      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');
      print('Response data is null: ${response.data == null}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data == null) {
          throw Exception('Réponse null du serveur');
        }
        
        try {
          // La réponse est déjà un Map<String, dynamic>
          final responseData = response.data;
          print('Response data type: ${responseData.runtimeType}');
          print('Response data parsed: $responseData');
          
          if (responseData is! Map<String, dynamic>) {
            throw Exception('Format de réponse invalide: ${responseData.runtimeType}');
          }
          
          if (responseData['data'] == null) {
            throw Exception('Données du produit manquantes dans la réponse');
          }
          
          return responseData;
        } catch (e) {
          print('Erreur lors du parsing de la réponse: $e');
          throw Exception('Erreur lors du parsing de la réponse: $e');
        }
      } else {
        // Log des détails de l'erreur pour le débogage
        print('Erreur de création de produit:');
        print('Status Code: ${response.statusCode}');
        print('Response Data: ${response.data}');
        print('Request Data: ${formData.fields}');
        print('Files Count: ${formData.files.length}');
        
        throw Exception('Erreur lors de la création du produit: ${response.statusCode} - ${response.data}');
      }
      
      } catch (e) {
        print('Erreur lors de la requête HTTP: $e');
        if (e is DioException) {
          print('DioException details:');
          print('Type: ${e.type}');
          print('Message: ${e.message}');
          print('Response: ${e.response?.data}');
          print('Status Code: ${e.response?.statusCode}');
        }
        rethrow;
      }
    } catch (e) {
      print('Erreur complète: $e');
      if (e is DioException) {
        print('DioException details:');
        print('Type: ${e.type}');
        print('Message: ${e.message}');
        print('Response: ${e.response?.data}');
        print('Status Code: ${e.response?.statusCode}');
      }
      throw Exception('Erreur de connexion lors de la création: $e');
    }
  }

  // Mettre à jour un produit avec images
  Future<Map<String, dynamic>> updateProductWithImages({
    required String productId,
    required String nom,
    required String description,
    required double prix,
    required String categorie,
    int? stock,
    List<PlatformFile>? imageFiles,
  }) async {
    if (_dio == null) {
      await initialize();
    }
    
    try {
      final formData = FormData();
      
      // Ajouter les données du produit
      formData.fields.addAll([
        MapEntry('nom', nom),
        MapEntry('description', description),
        MapEntry('prix', prix.toString()),
        MapEntry('categorie', categorie),
        if (stock != null) MapEntry('stock', stock.toString()),
      ]);

      // Ajouter les images si présentes
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (int i = 0; i < imageFiles.length; i++) {
          final platformFile = imageFiles[i];
          final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
          
          if (kIsWeb) {
            // Sur le web, utiliser les bytes directement
            if (platformFile.bytes != null) {
              formData.files.add(MapEntry(
                'images',
                MultipartFile.fromBytes(
                  platformFile.bytes!,
                  filename: fileName,
                ),
              ));
            }
          } else {
            // Sur mobile, utiliser le chemin du fichier
            formData.files.add(MapEntry(
              'images',
              await MultipartFile.fromFile(
                platformFile.path,
                filename: fileName,
              ),
            ));
          }
        }
      }

          final response = await _dio!.put(
            '${AppConfig.apiUrl}/products/$productId',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Erreur lors de la mise à jour du produit: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion lors de la mise à jour: $e');
    }
  }

  // Obtenir le chemin temporaire pour les images
  Future<String> getTemporaryPath() async {
    final directory = await getTemporaryDirectory();
    return directory.path;
  }

  // Vérifier la taille du fichier (max 5MB)
  bool isValidImageSize(PlatformFile file) {
    const maxSizeInBytes = 5 * 1024 * 1024; // 5MB
    return file.size <= maxSizeInBytes;
  }

  // Vérifier le type de fichier
  bool isValidImageType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  // Mettre à jour le token d'authentification
  Future<void> updateToken() async {
    try {
      await _apiClient.initialize();
      _token = _apiClient.token;
      print('Token mis à jour: $_token');
      print('Token isAuthenticated: ${_apiClient.isAuthenticated}');
    } catch (e) {
      print('Erreur lors de la mise à jour du token: $e');
      _token = null;
    }
  }

  // Vérifier si le service est initialisé
  bool get isInitialized => _dio != null;

  // Obtenir le statut du service
  String get serviceStatus {
    if (_dio == null) return 'Non initialisé';
    return 'Initialisé';
  }

  // Vérifier si le token est valide
  bool get hasValidToken => _token != null && _token!.isNotEmpty;
}
