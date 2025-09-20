import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../widgets/sidebar.dart';
import '../widgets/product_grid.dart';
import '../widgets/header.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductController>(
      init: ProductController(),
      builder: (controller) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 768;
            
            if (isMobile) {
              return _buildMobileLayout();
            } else {
              return _buildDesktopLayout();
            }
          },
        );
      },
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8F9FA),
      drawer: const Sidebar(),
      body: SafeArea(
        child: Column(
          children: [
            // Header avec bouton menu
            Header(
              onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
              isMobile: true,
            ),
            // Product grid
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                child: const ProductGrid(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Row(
          children: [
            // Sidebar
            const Sidebar(),
            // Main content
            Expanded(
              child: Column(
                children: [
                  // Header
                  const Header(),
                  // Product grid
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
                      child: const ProductGrid(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
