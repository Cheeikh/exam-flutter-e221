# Dashboard de Gestion de Produits

Une application Flutter moderne de gestion de produits avec GetX, implémentant un CRUD complet et une interface utilisateur élégante.

## 🚀 Fonctionnalités

- **Dashboard moderne** avec sidebar de navigation
- **Gestion complète des produits** (CRUD)
- **Recherche en temps réel** des produits
- **Filtrage par catégorie**
- **Interface responsive** et moderne
- **Gestion d'état** avec GetX
- **Service mock centralisé** pour faciliter l'intégration API

## 🏗️ Architecture

### Structure du projet
```
lib/
├── controllers/          # Contrôleurs GetX
│   └── product_controller.dart
├── models/              # Modèles de données
│   └── product.dart
├── services/            # Services (API/Mock)
│   └── product_service.dart
├── views/               # Pages principales
│   └── dashboard_page.dart
├── widgets/             # Widgets réutilisables
│   ├── sidebar.dart
│   ├── header.dart
│   ├── product_grid.dart
│   ├── product_card.dart
│   ├── product_search_bar.dart
│   └── demo_image.dart
└── main.dart
```

### Principes SOLID appliqués

1. **Single Responsibility Principle (SRP)**
   - Chaque classe a une responsabilité unique
   - `ProductController` gère uniquement l'état des produits
   - `ProductService` gère uniquement les opérations de données

2. **Open/Closed Principle (OCP)**
   - Le service est facilement extensible pour une vraie API
   - Les widgets sont modulaires et réutilisables

3. **Liskov Substitution Principle (LSP)**
   - Les modèles implémentent des interfaces cohérentes

4. **Interface Segregation Principle (ISP)**
   - Interfaces spécifiques pour chaque responsabilité

5. **Dependency Inversion Principle (DIP)**
   - Le contrôleur dépend d'abstractions (service)
   - Injection de dépendances avec GetX

## 🛠️ Technologies utilisées

- **Flutter** - Framework UI
- **GetX** - Gestion d'état et navigation
- **Material Design 3** - Design system

## 📦 Installation

1. Cloner le projet
```bash
git clone <repository-url>
cd exam_flutter
```

2. Installer les dépendances
```bash
flutter pub get
```

3. Lancer l'application
```bash
flutter run
```

## 🎯 Utilisation

### Gestion des produits

1. **Voir tous les produits** - La grille affiche tous les produits disponibles
2. **Rechercher** - Utilisez la barre de recherche pour filtrer les produits
3. **Ajouter un produit** - Cliquez sur "Add Group" pour créer un nouveau produit
4. **Modifier un produit** - Cliquez sur l'icône d'édition dans une carte produit
5. **Supprimer un produit** - Cliquez sur l'icône de suppression et confirmez

### Navigation

- **Sidebar** - Navigation principale avec sections organisées
- **Header** - Barre de recherche globale et profil utilisateur
- **Grille de produits** - Affichage principal des produits

## 🔧 Configuration

### Service Mock

Le service mock est configuré dans `lib/services/product_service.dart` et peut être facilement remplacé par une vraie API :

```dart
// Remplacer par une vraie API
class ApiProductService implements ProductService {
  // Implémentation API réelle
}
```

### Personnalisation

- **Couleurs** : Modifiez les couleurs dans les widgets
- **Données** : Ajoutez/modifiez les produits dans `ProductService`
- **Layout** : Ajustez la grille dans `ProductGrid`

## 🚀 Déploiement

### Web
```bash
flutter build web
```

### Mobile
```bash
flutter build apk  # Android
flutter build ios  # iOS
```

## 📝 Notes

- L'application utilise des icônes de démonstration au lieu d'images réelles
- Le service mock simule un délai de réseau de 500ms
- Toutes les opérations CRUD sont fonctionnelles
- L'interface est entièrement responsive

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request