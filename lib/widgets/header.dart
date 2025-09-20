import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../controllers/auth_controller.dart';
import '../views/my_products_page.dart';

class Header extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final bool isMobile;

  const Header({
    super.key,
    this.onMenuPressed,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isMobile ? 60 : 80,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 12 : 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
    );
  }

  Widget _buildMobileHeader() {
    return Row(
      children: [
        // Menu button
        if (onMenuPressed != null)
          IconButton(
            onPressed: onMenuPressed,
            icon: const Icon(
              Icons.menu,
              color: Color(0xFF6B7280),
              size: 24,
            ),
          ),
        
        // Search bar
        Expanded(
          child: Container(
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: TextField(
              onChanged: (value) {
                Get.find<ProductController>().searchProducts(value);
              },
              decoration: const InputDecoration(
                hintText: 'Rechercher...',
                hintStyle: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Color(0xFF9CA3AF),
                  size: 18,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 12),
        
        // User avatar
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF8B5CF6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Center(
            child: Text(
              'M',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopHeader() {
    return Row(
      children: [
        // Search bar
        Expanded(
          flex: 2,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: TextField(
              onChanged: (value) {
                Get.find<ProductController>().searchProducts(value);
              },
              decoration: const InputDecoration(
                hintText: 'Q Search...',
                hintStyle: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Color(0xFF9CA3AF),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 24),
        
        // Right side icons and user info
        Row(
          children: [
            // Mes Produits button
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                onPressed: () => Get.to(() => const MyProductsPage()),
                icon: const Icon(
                  Icons.inventory_2_outlined,
                  color: Color(0xFF6B7280),
                  size: 20,
                ),
                tooltip: 'Mes Produits',
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Notifications
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: Color(0xFF6B7280),
                size: 20,
              ),
            ),
            
            const SizedBox(width: 16),
            
            // User info and logout
            GetBuilder<AuthController>(
              builder: (authController) {
                return Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B5CF6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          authController.currentUser.value?.nom.isNotEmpty == true
                              ? authController.currentUser.value!.nom[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    Text(
                      authController.currentUser.value?.nom ?? 'Utilisateur',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Logout button
                    IconButton(
                      onPressed: () async {
                        await authController.logout();
                        Get.offAllNamed('/login');
                      },
                      icon: const Icon(
                        Icons.logout,
                        color: Color(0xFF6B7280),
                        size: 20,
                      ),
                      tooltip: 'Déconnexion',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
