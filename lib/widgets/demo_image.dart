import 'package:flutter/material.dart';

class DemoImage extends StatelessWidget {
  final String imageUrl;
  final String fallbackIcon;
  final Color backgroundColor;
  final Color iconColor;

  const DemoImage({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    this.backgroundColor = const Color(0xFFF3F4F6),
    this.iconColor = const Color(0xFF9CA3AF),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: _getImageWidget(),
    );
  }

  Widget _getImageWidget() {
    // Pour la démonstration, nous utilisons des icônes au lieu d'images réelles
    IconData iconData;
    
    switch (fallbackIcon) {
      case 'echo':
        iconData = Icons.speaker;
        break;
      case 'headphones1':
        iconData = Icons.headphones;
        break;
      case 'camera1':
        iconData = Icons.camera_alt;
        break;
      case 'headphones2':
        iconData = Icons.headset;
        break;
      case 'watch':
        iconData = Icons.watch;
        break;
      case 'camera2':
        iconData = Icons.camera;
        break;
      case 'polaroid':
        iconData = Icons.photo_camera;
        break;
      default:
        iconData = Icons.image;
    }

    return Center(
      child: Icon(
        iconData,
        size: 48,
        color: iconColor,
      ),
    );
  }
}
