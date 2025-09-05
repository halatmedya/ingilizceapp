import 'package:flutter/material.dart';
import 'package:ingilizce_app/screens/categories_screen.dart';
import 'package:ingilizce_app/screens/search_screen.dart';
import 'package:ingilizce_app/screens/favorites_page.dart' as fav;
import 'package:ingilizce_app/screens/explore_screen.dart';
import 'package:ingilizce_app/screens/self_test_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Her zaman iPhone çerçevesi kullan
        bool isDesktop = constraints.maxWidth > 600;
        double frameWidth = isDesktop ? 390 : constraints.maxWidth;
        double frameHeight = isDesktop ? 844 : constraints.maxHeight;
        
        return Scaffold(
          backgroundColor: const Color(0xFF1A1A1A),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF2C2C2C),
                  const Color(0xFF3A3A3A),
                  const Color(0xFFD4C5B0),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Center(
              child: Container(
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(isDesktop ? 45 : 0),
                  border: isDesktop ? Border.all(
                    color: const Color(0xFF1C1C1E),
                    width: 8,
                  ) : null,
                  boxShadow: isDesktop ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 60,
                      offset: const Offset(0, 20),
                    ),
                  ] : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(isDesktop ? 37 : 0),
                  child: Stack(
                    children: [
                      // iPhone notch (sadece desktop'ta)
                      if (isDesktop)
                        Positioned(
                          top: 0,
                          left: frameWidth * 0.3,
                          right: frameWidth * 0.3,
                          child: Container(
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1C1C1E),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15),
                              ),
                            ),
                          ),
                        ),
                      // Ana içerik
                      Positioned(
                        top: isDesktop ? 30 : 0,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildMobileContent(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileContent(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFB),
      appBar: AppBar(
        title: const Text(
          'İngilizce App',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/arkaplan.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFfde7b5).withOpacity(0.8),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10.0, 20.0, 10.0, 20.0),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 16,
                  children: [
                    _buildImageButton(
                      context,
                      assetPath: 'assets/Kategoriler.webp',
                      semanticsLabel: 'Kategoriler',
                      size: 185, // restore 185 for Kategoriler
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CategoriesScreen(),
                        ),
                      ),
                    ),
                    _buildImageButton(
                      context,
                      assetPath: 'assets/Keşfet.webp',
                      semanticsLabel: 'Keşfet',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ExploreScreen(),
                        ),
                      ),
                    ),
                    _buildImageButton(
                      context,
                      assetPath: 'assets/Kendini Test Et.webp',
                      semanticsLabel: 'Kendini Test Et',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SelfTestMenuScreen(),
                        ),
                      ),
                    ),
                    _buildImageButton(
                      context,
                      assetPath: 'assets/Ara.webp',
                      semanticsLabel: 'Ara',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SearchScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                  const SizedBox(height: 16),
                  _buildImageButton(
                    context,
                    assetPath: 'assets/Favoriler.webp',
                    semanticsLabel: 'Favoriler',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const fav.FavoritesPage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Replace previous icon button with an image-based button using uploaded assets
  Widget _buildImageButton(
    BuildContext context, {
    required String assetPath,
    required String semanticsLabel,
    required VoidCallback onTap,
    double size = 170, // restore default 170 for others
  }) {
    const double radius = 28;
    return Center(
      child: Semantics(
        label: semanticsLabel,
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                assetPath,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
