import '../config/app_config.dart';

class ProductImage {
  final String filename;
  final String originalName;
  final String mimetype;
  final int size;
  final String url;

  const ProductImage({
    required this.filename,
    required this.originalName,
    required this.mimetype,
    required this.size,
    required this.url,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      filename: json['filename'] as String,
      originalName: json['originalName'] as String,
      mimetype: json['mimetype'] as String,
      size: json['size'] as int,
      url: json['url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'originalName': originalName,
      'mimetype': mimetype,
      'size': size,
      'url': url,
    };
  }

  // Méthode pour obtenir l'URL complète de l'image en utilisant l'endpoint manuel
  String get fullImageUrl {
    // Utiliser directement la clé filename pour construire l'URL complète
    // GET /uploads/products/{filename}
    return '${AppConfig.imagesBaseUrl}/$filename';
  }
}

class Product {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final String categorie;
  final int? stock;
  final List<ProductImage> images;
  final String proprietaire;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix,
    required this.categorie,
    this.stock,
    required this.images,
    required this.proprietaire,
    required this.createdAt,
    required this.updatedAt,
  });

  Product copyWith({
    String? id,
    String? nom,
    String? description,
    double? prix,
    String? categorie,
    int? stock,
    List<ProductImage>? images,
    String? proprietaire,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      prix: prix ?? this.prix,
      categorie: categorie ?? this.categorie,
      stock: stock ?? this.stock,
      images: images ?? this.images,
      proprietaire: proprietaire ?? this.proprietaire,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'prix': prix,
      'categorie': categorie,
      'stock': stock,
      'images': images.map((image) => image.toJson()).toList(),
      'proprietaire': proprietaire,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      nom: json['nom'] as String? ?? '',
      description: json['description'] as String? ?? '',
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      categorie: json['categorie'] as String? ?? '',
      stock: json['stock'] as int?,
      images: (json['images'] as List<dynamic>?)
          ?.map((imageJson) => ProductImage.fromJson(imageJson as Map<String, dynamic>))
          .toList() ?? [],
      proprietaire: _extractProprietaireId(json['proprietaire']),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  // Méthode pour extraire l'ID du propriétaire
  static String _extractProprietaireId(dynamic proprietaire) {
    if (proprietaire is String) {
      return proprietaire;
    } else if (proprietaire is Map<String, dynamic>) {
      return proprietaire['_id'] as String? ?? proprietaire['id'] as String? ?? '';
    }
    return '';
  }

  // Méthode pour parser les dates de manière sécurisée
  static DateTime _parseDateTime(dynamic dateString) {
    if (dateString == null) return DateTime.now();
    try {
      return DateTime.parse(dateString as String);
    } catch (e) {
      return DateTime.now();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  // Méthode pour obtenir l'URL de la première image
  String? get firstImageUrl {
    if (images.isEmpty) return null;
    return images.first.fullImageUrl;
  }

  // Méthode pour obtenir toutes les URLs d'images
  List<String> get allImageUrls {
    return images.map((image) => image.fullImageUrl).toList();
  }

  @override
  String toString() {
    return 'Product(id: $id, nom: $nom, description: $description, prix: $prix, categorie: $categorie, stock: $stock, images: ${images.length})';
  }
}
