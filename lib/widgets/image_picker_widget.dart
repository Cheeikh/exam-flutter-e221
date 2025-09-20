import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_upload_service.dart';
import 'image_permission_handler.dart';

// Type union pour gérer les fichiers sur différentes plateformes
class PlatformFile {
  final String path;
  final String name;
  final int size;
  final Uint8List? bytes;
  
  PlatformFile({
    required this.path,
    required this.name,
    required this.size,
    this.bytes,
  });
  
  // Factory pour créer depuis XFile
  factory PlatformFile.fromXFile(XFile xFile, {Uint8List? bytes}) {
    return PlatformFile(
      path: xFile.path,
      name: xFile.name,
      size: bytes?.length ?? 0,
      bytes: bytes,
    );
  }
}

class ImagePickerWidget extends StatefulWidget {
  final List<PlatformFile>? initialImages;
  final Function(List<PlatformFile>) onImagesChanged;
  final int maxImages;
  final bool enabled;

  const ImagePickerWidget({
    super.key,
    this.initialImages,
    required this.onImagesChanged,
    this.maxImages = 5,
    this.enabled = true,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();
  late final ImageUploadService _imageUploadService;
  List<PlatformFile> _selectedImages = [];
  bool _isServiceInitialized = false;

  @override
  void initState() {
    super.initState();
    _selectedImages = widget.initialImages ?? [];
    _initializeService();
  }

  Future<void> _initializeService() async {
    try {
      _imageUploadService = ImageUploadService();
      await _imageUploadService.initialize();
      _isServiceInitialized = true;
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation du service d\'images: $e');
      _isServiceInitialized = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre et bouton d'ajout
        Row(
          children: [
            Text(
              'Images du produit',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
            const Spacer(),
            if (widget.enabled && _selectedImages.length < widget.maxImages)
              ElevatedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate, size: 18),
                label: const Text('Ajouter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Informations sur les contraintes
        Text(
          'Formats acceptés: JPEG, PNG, GIF, WebP (max 5MB chacune)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF6B7280),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Grille d'images
        if (_selectedImages.isEmpty)
          _buildEmptyState()
        else
          _buildImageGrid(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFD1D5DB),
          style: BorderStyle.solid,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFF9FAFB),
      ),
      child: InkWell(
        onTap: widget.enabled ? _pickImages : null,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: widget.enabled 
                  ? const Color(0xFF6B7280)
                  : const Color(0xFFD1D5DB),
            ),
            const SizedBox(height: 8),
            Text(
              widget.enabled 
                  ? 'Appuyez pour ajouter des images'
                  : 'Aucune image sélectionnée',
              style: TextStyle(
                color: widget.enabled 
                    ? const Color(0xFF6B7280)
                    : const Color(0xFFD1D5DB),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: _selectedImages.length + (widget.enabled && _selectedImages.length < widget.maxImages ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < _selectedImages.length) {
          return _buildImageItem(_selectedImages[index], index);
        } else {
          return _buildAddButton();
        }
      },
    );
  }

  Widget _buildImageItem(PlatformFile imageFile, int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Stack(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildImageWidget(imageFile),
          ),
          
          // Bouton de suppression
          if (widget.enabled)
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeImage(index),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          
          // Indicateur de validation
          Positioned(
            bottom: 4,
            left: 4,
            child: _buildValidationIndicator(imageFile),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFD1D5DB),
          style: BorderStyle.solid,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFF9FAFB),
      ),
      child: InkWell(
        onTap: _pickImages,
        borderRadius: BorderRadius.circular(8),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              size: 32,
              color: Color(0xFF6B7280),
            ),
            SizedBox(height: 4),
            Text(
              'Ajouter',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageWidget(PlatformFile imageFile) {
    if (kIsWeb) {
      // Sur le web, utiliser Image.memory avec les bytes
      if (imageFile.bytes != null) {
        return Image.memory(
          imageFile.bytes!,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        );
      } else {
        // Fallback avec Image.network si pas de bytes
        return Image.network(
          imageFile.path,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            );
          },
        );
      }
    } else {
      // Sur mobile, utiliser Image.file
      return Image.file(
        File(imageFile.path),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported),
          );
        },
      );
    }
  }

  Widget _buildValidationIndicator(PlatformFile imageFile) {
    // Si le service n'est pas initialisé, afficher un indicateur neutre
    if (!_isServiceInitialized) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.help_outline,
          color: Colors.white,
          size: 12,
        ),
      );
    }

    final isValidSize = _isValidImageSize(imageFile);
    final isValidType = _isValidImageType(imageFile.name);
    
    if (isValidSize && isValidType) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          color: Colors.white,
          size: 12,
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.warning,
          color: Colors.white,
          size: 12,
        ),
      );
    }
  }

  Future<void> _pickImages() async {
    try {
      // Vérifier les permissions d'accès aux images (seulement sur mobile)
      if (!kIsWeb) {
        final hasPermissions = await ImagePermissionHandler.checkImagePermissions();
        if (!hasPermissions) {
          final granted = await ImagePermissionHandler.requestImagePermissions();
          if (!granted) {
            await ImagePermissionHandler.showPermissionDialog(context);
            return;
          }
        }
      }

      // Vérifier si le service est initialisé
      if (!_isServiceInitialized) {
        await _initializeService();
        if (!_isServiceInitialized) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur lors de l\'initialisation du service d\'images'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      
      if (pickedFiles.isNotEmpty) {
        final List<PlatformFile> newImages = [];
        
        for (final xFile in pickedFiles) {
          Uint8List? bytes;
          if (kIsWeb) {
            // Sur le web, lire les bytes directement
            bytes = await xFile.readAsBytes();
            print('Bytes lus pour ${xFile.name}: ${bytes.length} bytes');
          }
          
          final platformFile = PlatformFile(
            name: xFile.name,
            size: bytes?.length ?? await xFile.length(),
            bytes: bytes,
            path: kIsWeb ? '' : xFile.path,
          );
          
          print('PlatformFile créé: ${platformFile.name}, taille: ${platformFile.size}, bytes: ${platformFile.bytes != null}');
          newImages.add(platformFile);
        }
        
        // Vérifier le nombre maximum d'images
        final totalImages = _selectedImages.length + newImages.length;
        if (totalImages > widget.maxImages) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Maximum ${widget.maxImages} images autorisées'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }
        
        // Vérifier la validité des images
        for (final imageFile in newImages) {
          if (!_isValidImageSize(imageFile)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('L\'image ${imageFile.name} dépasse 5MB'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
          
          if (!_isValidImageType(imageFile.name)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Format d\'image non supporté: ${imageFile.name}'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }
        
        setState(() {
          _selectedImages.addAll(newImages);
        });
        
        print('Images ajoutées, total: ${_selectedImages.length}');
        widget.onImagesChanged(_selectedImages);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la sélection des images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
    widget.onImagesChanged(_selectedImages);
  }

  // Méthodes de validation d'images
  bool _isValidImageSize(PlatformFile imageFile) {
    const maxSizeInBytes = 5 * 1024 * 1024; // 5MB
    return imageFile.size <= maxSizeInBytes;
  }

  bool _isValidImageType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }
}
