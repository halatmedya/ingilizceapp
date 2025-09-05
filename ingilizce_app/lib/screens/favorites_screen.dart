import 'package:flutter/material.dart';

// Legacy screen kept only for backward references. Not used anymore.
// Please use FavoritesPage (fav.FavoritesPage) instead.

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    // no-op: only to keep this screen compiling
    await Future<void>.delayed(const Duration(milliseconds: 1));
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoriler (Legacy)'),
        backgroundColor: const Color(0xFFD65076),
      ),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Bu ekran artık kullanılmıyor. Lütfen ana menüden Favoriler sayfasını açın.',
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    );
  }
}
