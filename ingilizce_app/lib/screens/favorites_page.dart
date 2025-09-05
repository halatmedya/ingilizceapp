import 'package:flutter/material.dart';
import 'package:ingilizce_app/services/favorites_service.dart';
import 'package:ingilizce_app/services/excel_service.dart';
import 'package:ingilizce_app/models/book.dart';
import 'package:ingilizce_app/screens/book_reading_screen.dart';
import 'package:ingilizce_app/widgets/framed_scaffold.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Map<String, dynamic>> favorites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      List<Map<String, dynamic>> loadedFavorites = 
          await FavoritesService.getFavorites();
      setState(() {
        favorites = loadedFavorites;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Favoriler yüklenirken hata oluştu: $e')),
      );
    }
  }

  Future<void> _navigateToFavoritePage(String bookTitle, int pageIndex) async {
    try {
      List<Book> allBooks = await ExcelService.loadBooks();
      
      Book? targetBook;
      for (Book book in allBooks) {
        if (book.title == bookTitle) {
          targetBook = book;
          break;
        }
      }
      
      if (targetBook != null) {
        if (!mounted) return;
    Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookReadingScreen(
      book: targetBook!,
              initialPageIndex: pageIndex,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kitap bulunamadı')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sayfa açılırken hata oluştu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => _buildFavoritesContent(),
    );
  }

  Widget _buildFavoritesContent() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5DA2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Favoriler ❤️'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFDFCFB),
              const Color(0xFFFFEEF5),
              const Color(0xFFFFD6E8),
              const Color(0xFFFFC2DF),
            ],
          ),
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF5DA2)),
                ),
              )
            : favorites.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_outline,
                          size: 80,
                          color: const Color(0xFFFF5DA2).withOpacity(0.5),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Henüz hiç favori eklenmemiş',
                          style: TextStyle(
                            color: const Color(0xFF6C63FF),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Kitap okurken kalp simgesine tıklayarak\nfavori sayfalar ekleyebilirsiniz',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF6C63FF).withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2 / 3,
                    ),
                    itemBuilder: (context, index) {
                      final favorite = favorites[index];
                      final String title = favorite['bookTitle'] ?? '';
                      final int pageIndex = favorite['pageIndex'] ?? 0;
                      final String? imagePath = favorite['imagePath'];
                      final ts = favorite['timestamp'];
                      String dateText = '';
                      if (ts is int && ts > 0) {
                        final dt = DateTime.fromMillisecondsSinceEpoch(ts);
                        dateText = '${dt.day}/${dt.month}/${dt.year}';
                      } else if (ts is String) {
                        final parsed = int.tryParse(ts);
                        if (parsed != null && parsed > 0) {
                          final dt = DateTime.fromMillisecondsSinceEpoch(parsed);
                          dateText = '${dt.day}/${dt.month}/${dt.year}';
                        }
                      }

                      return GestureDetector(
                        onTap: () => _navigateToFavoritePage(title, pageIndex),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFFFF5DA2).withOpacity(0.35),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF5DA2).withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Stack(
                              children: [
                                // Cover image
                                Positioned.fill(
                                  child: imagePath != null && imagePath.isNotEmpty
                                      ? Image.asset(
                                          imagePath,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stack) {
                                            return Container(
                                              color: const Color(0xFFFFEEF5),
                                              child: const Center(
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  color: Color(0xFF6C63FF),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          color: const Color(0xFFFFEEF5),
                                          child: const Center(
                                            child: Icon(
                                              Icons.image,
                                              color: Color(0xFF6C63FF),
                                            ),
                                          ),
                                        ),
                                ),
                                // Gradient overlay bottom
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: 80,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.black.withOpacity(0.55),
                                          Colors.black.withOpacity(0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Labels
                                Positioned(
                                  left: 10,
                                  right: 10,
                                  bottom: 10,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Sayfa ${pageIndex + 1}',
                                            style: const TextStyle(
                                              color: Color(0xFFFFE2EC),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            dateText,
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
