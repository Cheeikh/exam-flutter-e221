import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/my_products_page.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
          // Logo section
          Container(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.dashboard,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Substance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation menu
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(
                    icon: Icons.dashboard_outlined,
                    title: 'Overview',
                    isActive: false,
                    onTap: () {},
                  ),
                  
                  _buildNavItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Product',
                    isActive: true,
                    hasSubmenu: true,
                    onTap: () {},
                  ),
                  
                  // Submenu for Product
                  Container(
                    margin: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
                    child: Column(
                      children: [
                        _buildSubNavItem(
                          title: 'All Products',
                          isActive: false,
                          onTap: () {},
                        ),
                        _buildSubNavItem(
                          title: 'Categories',
                          isActive: false,
                          onTap: () {},
                        ),
                        _buildSubNavItem(
                          title: 'Group',
                          isActive: true,
                          onTap: () {},
                        ),
                        _buildSubNavItem(
                          title: 'Mes Produits',
                          isActive: false,
                          onTap: () {
                            Get.to(() => const MyProductsPage());
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  _buildNavItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Orders',
                    isActive: false,
                    hasSubmenu: true,
                    onTap: () {},
                  ),
                  
                  _buildNavItem(
                    icon: Icons.people_outline,
                    title: 'Customers',
                    isActive: false,
                    hasSubmenu: true,
                    onTap: () {},
                  ),
                  
                  _buildNavItem(
                    icon: Icons.chat_bubble_outline,
                    title: 'Manage Reviews',
                    isActive: false,
                    onTap: () {},
                  ),
                  
                  _buildNavItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Checkout',
                    isActive: false,
                    onTap: () {},
                  ),
                  
                  _buildNavItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    isActive: false,
                    onTap: () {},
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Help section
                  const Text(
                    'Help',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildHelpItem('Technical help'),
                  _buildHelpItem('Contact us'),
                  
                  const Spacer(),
                  
                  // Upgrade section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Release you maximal potential software',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Upgrade to Pro',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required bool isActive,
    bool hasSubmenu = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Material(
        color:  Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color:  const Color(0xFF6B7280),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:  const Color(0xFF374151),
                    ),
                  ),
                ),
                if (hasSubmenu)
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: const Color(0xFF6B7280),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubNavItem({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      width: double.infinity,
      child: Material(
        color: isActive ? const Color.fromARGB(255, 230, 229, 249): Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive ? const Color(0xFF8B5CF6) : const Color(0xFF6B7280),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpItem(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
}
