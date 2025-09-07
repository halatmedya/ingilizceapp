import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/excel_service.dart';
import '../services/asset_preloader.dart';
import 'book_reading_screen.dart';
import '../widgets/framed_scaffold.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Book> books = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    try {
      List<Book> loadedBooks = await ExcelService.loadBooks();
      setState(() {
        books = loadedBooks;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kitaplar yüklenirken hata oluştu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => _buildMobileContent(),
    );
  }

  Widget _buildMobileContent() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5DC),
      appBar: AppBar(
        title: const Text('Kategoriler 📚'),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6B5B95),
              ),
            )
          : books.isEmpty
              ? const Center(
                  child: Text(
                    'Kitap bulunamadı',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF4A4A4A),
                    ),
                  ),
                )
              : Container(
      decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
        const Color(0xFFF5F5DC), // Bej
        const Color(0xFFEDE7D9), // Koyu bej
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 2 / 3, // 2:3 oranı
                      ),
                      itemCount: books.length,
                      itemBuilder: (context, index) {
                        return _buildBookCard(books[index]);
                      },
                    ),
                  ),
                ),
    );
  }

  Widget _buildBookCard(Book book) {
    return GestureDetector(
      onTap: () async {
        // Loading dialog göster ve asset'leri preload et
        bool? result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return PreloadingDialog(
              title: 'Kitap Hazırlanıyor...',
              isExplore: false,
              isTest: false,
              preloadFunction: (onProgress) async {
                await AssetPreloader.preloadBookAssets(
                  context: context,
                  book: book,
                  onProgress: onProgress,
                );
              },
            );
          },
        );

        // Preloading tamamlandıysa kitabı aç
        if (result == true && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookReadingScreen(book: book),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Kapak resmi
              book.coverImage.isNotEmpty
                  ? Image.asset(
                      book.coverImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFF6B5B95),
                          child: const Icon(
                            Icons.book,
                            size: 60,
                            color: Colors.white,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFF6B5B95),
                      child: const Icon(
                        Icons.book,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
              // Başlık overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Text(
                    book.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
