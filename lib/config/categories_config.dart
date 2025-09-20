class CategoriesConfig {
  // Liste prédéfinie des catégories de produits
  static const List<String> categories = [
    'electronique',
    'vetements',
    'maison',
    'sport',
    'livres',
    'autre',
  ];

  // Obtenir toutes les catégories
  static List<String> getAllCategories() {
    return List.from(categories);
  }

  // Vérifier si une catégorie existe
  static bool isValidCategory(String category) {
    return categories.contains(category.toLowerCase());
  }

  // Obtenir la catégorie par défaut
  static String getDefaultCategory() {
    return categories.first;
  }

  // Obtenir les catégories pour l'affichage (avec majuscule)
  static List<String> getDisplayCategories() {
    return categories.map((category) => 
      category[0].toUpperCase() + category.substring(1)
    ).toList();
  }

  // Obtenir la catégorie normalisée (en minuscules)
  static String normalizeCategory(String category) {
    return category.toLowerCase();
  }
}
