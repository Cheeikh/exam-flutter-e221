import 'package:flutter/material.dart';

class ImagePermissionHandler {
  static Future<bool> requestImagePermissions() async {
    try {
      // Pour l'instant, on assume que les permissions sont accordées
      // L'image_picker gère automatiquement les permissions
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la demande de permissions: $e');
      return false;
    }
  }

  static Future<bool> checkImagePermissions() async {
    try {
      // Pour l'instant, on assume que les permissions sont accordées
      // L'image_picker gère automatiquement les permissions
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la vérification des permissions: $e');
      return false;
    }
  }

  static Future<void> showPermissionDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permissions requises'),
          content: const Text(
            'Cette application a besoin d\'accéder à vos photos pour sélectionner des images. '
            'Veuillez autoriser l\'accès dans les paramètres de votre appareil.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}