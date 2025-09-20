import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/product_search_bar.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/category_selector.dart';
import '../config/categories_config.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<ProductController>(
      builder: (controller) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Title and search bar
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 768;
                
                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Group',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ProductSearchBar(isMobile: true),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              _showAddProductDialog(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Icon(Icons.add, size: 20),
                          ),
                        ],
                      ),
                    ],
                  );
                } else {
                  return Row(
                    children: [
                      const Text(
                        'Group',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Search bar for groups
                      const ProductSearchBar(),
                      
                      const SizedBox(width: 16),
                      
                      // Add Group button
                      ElevatedButton.icon(
                        onPressed: () {
                          _showAddProductDialog(context);
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Group'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B5CF6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            
            const SizedBox(height: 32),
            
            // Products grid
            if (controller.isLoading.value)
              const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                ),
              )
            else if (controller.products.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun produit trouvé',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 768;
                  final isTablet = constraints.maxWidth < 1024;
                  
                  int crossAxisCount;
                  double childAspectRatio;
                  double crossAxisSpacing;
                  double mainAxisSpacing;
                  
                  if (isMobile) {
                    crossAxisCount = 1;
                    childAspectRatio = 1.2;
                    crossAxisSpacing = 0;
                    mainAxisSpacing = 16;
                  } else if (isTablet) {
                    crossAxisCount = 2;
                    childAspectRatio = 0.9;
                    crossAxisSpacing = 16;
                    mainAxisSpacing = 16;
                  } else {
                    crossAxisCount = 4;
                    childAspectRatio = 0.8;
                    crossAxisSpacing = 20;
                    mainAxisSpacing = 20;
                  }
                  
                  // Calculer la hauteur nécessaire pour la grille
                  final itemHeight = constraints.maxWidth / crossAxisCount / childAspectRatio;
                  final rowCount = (controller.products.length / crossAxisCount).ceil();
                  final gridHeight = rowCount * itemHeight + (rowCount - 1) * mainAxisSpacing;
                  
                  return SizedBox(
                    height: gridHeight,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: childAspectRatio,
                        crossAxisSpacing: crossAxisSpacing,
                        mainAxisSpacing: mainAxisSpacing,
                      ),
                      itemCount: controller.products.length,
                      itemBuilder: (context, index) {
                        final product = controller.products[index];
                        return ProductCard(
                          product: product,
                          onEdit: () => _showEditProductDialog(context, product),
                          onDelete: () => _showDeleteConfirmationDialog(context, product),
                        );
                      },
                    ),
                  );
                },
              ),
            
            // Error message
            if (controller.errorMessage.value.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.errorMessage.value,
                        style: TextStyle(color: Colors.red[600]),
                      ),
                    ),
                    IconButton(
                      onPressed: () => controller.errorMessage.value = '',
                      icon: const Icon(Icons.close, size: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddProductDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddProductDialog(),
    );
  }

  void _showEditProductDialog(BuildContext context, product) {
    showDialog(
      context: context,
      builder: (context) => AddProductDialog(product: product),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le produit'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${product.nom}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Get.find<ProductController>().deleteProduct(product.id);
              Navigator.of(context).pop();
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Dialog pour ajouter/éditer un produit
class AddProductDialog extends StatefulWidget {
  final dynamic product;
  
  const AddProductDialog({super.key, this.product});

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  String? _selectedCategory;
  List<PlatformFile> _selectedImages = [];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product.nom;
      _descriptionController.text = widget.product.description;
      _priceController.text = widget.product.prix.toString();
      _stockController.text = (widget.product.stock ?? 0).toString();
      _selectedCategory = widget.product.categorie;
    } else {
      _selectedCategory = CategoriesConfig.getDefaultCategory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    
    return Dialog(
      child: Container(
        width: isMobile ? double.infinity : 500,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: isMobile ? double.infinity : 500,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header du dialog
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF8B5CF6),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.product == null ? 'Ajouter un produit' : 'Modifier le produit',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Contenu scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du produit',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez saisir le nom du produit';
                  }
                  if (value.length < 2) {
                    return 'Le nom doit contenir au moins 2 caractères';
                  }
                  if (value.length > 100) {
                    return 'Le nom ne peut pas dépasser 100 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez saisir la description';
                  }
                  if (value.length < 10) {
                    return 'La description doit contenir au moins 10 caractères';
                  }
                  if (value.length > 500) {
                    return 'La description ne peut pas dépasser 500 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Prix
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Prix (€)',
                  border: OutlineInputBorder(),
                  prefixText: '€ ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Prix requis';
                  }
                  final price = double.tryParse(value);
                  if (price == null) {
                    return 'Prix invalide';
                  }
                  if (price < 0) {
                    return 'Le prix doit être positif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              // Stock
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Stock (optionnel)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final stock = int.tryParse(value);
                    if (stock == null) {
                      return 'Stock invalide';
                    }
                    if (stock < 0) {
                      return 'Le stock doit être positif';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              // Sélecteur de catégorie
              CategorySelector(
                initialCategory: _selectedCategory,
                onCategoryChanged: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Catégorie requise';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              // Sélection d'images
              ImagePickerWidget(
                initialImages: _selectedImages,
                onImagesChanged: (images) {
                  print('Callback onImagesChanged appelée avec ${images.length} images');
                  setState(() {
                    _selectedImages = images;
                  });
                  print('_selectedImages mis à jour: ${_selectedImages.length}');
                },
                maxImages: 5,
                enabled: true,
              ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions du dialog
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(widget.product == null ? 'Ajouter' : 'Modifier'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Debug: Afficher les images sélectionnées avant envoi
        print('=== DEBUG AVANT ENVOI ===');
        print('Images sélectionnées: ${_selectedImages.length}');
        for (int i = 0; i < _selectedImages.length; i++) {
          final img = _selectedImages[i];
          print('Image $i: ${img.name} (${img.size} bytes, bytes: ${img.bytes != null}, path: "${img.path}")');
        }
        print('=== FIN DEBUG ===');
        
        final productController = Get.find<ProductController>();
        
        if (widget.product == null) {
          // Créer un nouveau produit avec images
          print('Images sélectionnées dans ProductGrid: ${_selectedImages.length}');
          for (int i = 0; i < _selectedImages.length; i++) {
            final image = _selectedImages[i];
            print('Image $i dans ProductGrid: ${image.name}, taille: ${image.size}, bytes: ${image.bytes != null}');
          }
          
          await productController.createProductWithImages(
            nom: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            prix: double.parse(_priceController.text),
            categorie: _selectedCategory ?? CategoriesConfig.getDefaultCategory(),
            stock: _stockController.text.isNotEmpty ? int.parse(_stockController.text) : null,
            imageFiles: _selectedImages.isNotEmpty ? _selectedImages : null,
          );
        } else {
          // Mettre à jour un produit existant avec images
          await productController.updateProductWithImages(
            productId: widget.product.id,
            nom: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            prix: double.parse(_priceController.text),
            categorie: _selectedCategory ?? CategoriesConfig.getDefaultCategory(),
            stock: _stockController.text.isNotEmpty ? int.parse(_stockController.text) : null,
            imageFiles: _selectedImages.isNotEmpty ? _selectedImages : null,
          );
        }

        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }
}
