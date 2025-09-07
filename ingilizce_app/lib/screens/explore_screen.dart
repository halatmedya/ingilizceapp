import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import '../services/excel_service.dart';
import '../services/audio_service.dart';
import '../services/favorites_service.dart';
import '../services/asset_preloader.dart';
import '../widgets/framed_scaffold.dart';
import '../widgets/explore_loading_dialog.dart';
import '../widgets/modern_app_bar.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<BookPage> randomPages = [];
  bool isLoading = true;
  late PageController _pageController;
  int currentPageIndex = 0;
  bool isAudioPlaying = false;
  Map<int, bool> favoriteStates = {};
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // Loading'i initState'den sonra başlat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && isLoading) {
        _showLoadingAndLoad();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Loading çağrısını kaldırdık
  }

  Future<void> _showLoadingAndLoad() async {
    // Loading sayfasına navigate et
    bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) {
          return ExploreLoadingDialog(
            loadFunction: _loadRandomPages,
          );
        },
      ),
    );

    // Loading tamamlandıysa normal akışa devam et
    if (result == true && mounted) {
      // Loading başarıyla tamamlandı, şimdi ses çal
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && randomPages.isNotEmpty) {
          _playCurrentPageAudio();
        }
      });
    } else if (result != true && mounted) {
      // Eğer loading iptal oldu ise geri git
      Navigator.of(context).pop();
    }
  }

  Future<void> _loadRandomPages() async {
    try {
      List<Book> allBooks = await ExcelService.loadBooks();
      List<BookPage> allPages = [];
      
      // Tüm kitaplardan tüm sayfaları topla
      for (Book book in allBooks) {
        allPages.addAll(book.pages);
      }

      // Karıştır
      allPages.shuffle();

      randomPages = allPages;
      isLoading = false;

      _loadFavoriteStates();
      
      // Loading ekranı kapandıktan sonra ses çal
      // Bu metod loading dialog'undan çağrıldığı için
      // ses çalmayı daha sonraya ertele
    } catch (e) {
      isLoading = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İçerik yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  Future<void> _loadFavoriteStates() async {
    for (int i = 0; i < randomPages.length; i++) {
      bool isFav = await FavoritesService.isFavorite('Keşfet', i);
      setState(() {
        favoriteStates[i] = isFav;
      });
    }
  }

  Future<void> _playCurrentPageAudio() async {
    if (randomPages.isNotEmpty && currentPageIndex < randomPages.length) {
      try {
        String audioPath = randomPages[currentPageIndex].audioPath;
        if (audioPath.isNotEmpty) {
          await AudioService.playAudio(audioPath);
          setState(() {
            isAudioPlaying = true;
          });
        }
      } catch (e) {
        debugPrint('Ses çalma hatası: $e');
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (randomPages.isNotEmpty && currentPageIndex < randomPages.length) {
      bool currentState = favoriteStates[currentPageIndex] ?? false;
      
      if (currentState) {
        await FavoritesService.removeFromFavorites('Keşfet', currentPageIndex);
      } else {
        await FavoritesService.addToFavorites(
          'Keşfet',
          currentPageIndex,
          randomPages[currentPageIndex].imagePath,
        );
      }
      
      setState(() {
        favoriteStates[currentPageIndex] = !currentState;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    AudioService.stopAudio();
    _noteController.dispose();
    super.dispose();
  }

  void _showNoteDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 16,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF8F9FA),
                Color(0xFFE9ECEF),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C2A8).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.note_add,
                      color: Color(0xFF00C2A8),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Not Al 📝',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Text field with modern design
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _noteController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Öğrendiğin kelimeler veya düşüncelerini buraya yaz...',
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'İptal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00C2A8),
                            Color(0xFF00A693),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00C2A8).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('Not başarıyla kaydedildi! ✅'),
                                ],
                              ),
                              backgroundColor: const Color(0xFF00C2A8),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                          _noteController.clear();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Kaydet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _shareCurrentPage() {
    final idx = currentPageIndex + 1;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Keşfet - Sayfa $idx paylaşılacak (demo)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => _buildMobileContent(),
    );
  }

  Widget _buildMobileContent() {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFB),
      appBar: ModernAppBar(
        title: 'Keşfet 🔍',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              _loadRandomPages();
            },
          ),
        ],
      ),
  body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
      const Color(0xFFFDFCFB),
      const Color(0xFFE9FBF8),
      const Color(0xFFD2F7F0),
            ],
          ),
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF88B04B),
                ),
              )
            : randomPages.isEmpty
                ? const Center(
                    child: Text(
                      'İçerik bulunamadı',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF4A4A4A),
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        scrollDirection: Axis.vertical,
                        itemCount: randomPages.length,
                        onPageChanged: (index) {
                          setState(() {
                            currentPageIndex = index;
                          });
                          
                          // Kısa delay ile otomatik ses çal
                          Future.delayed(const Duration(milliseconds: 500), () {
                            _playCurrentPageAudio();
                          });
                          
                          // Background'da sonraki 20 sayfayı preload et
                          _preloadNextPagesInBackground(index);
                        },
                        itemBuilder: (context, index) {
                          return _buildPageContent(randomPages[index]);
                        },
                      ),
                      // Sayfa göstergesi
                      Positioned(
                        top: 15,
                        right: 15,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            '${currentPageIndex + 1}/${randomPages.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildPageContent(BookPage page) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFE8E0D0),
            const Color(0xFFD0C8B8),
            const Color(0xFFB8B0A0),
            const Color(0xFFA8A098),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Column(
        children: [
          // Ana görsel
          Expanded(
            flex: 8,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
        child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  page.imagePath,
          fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFCCCCCC),
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 60,
                          color: Color(0xFF888888),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          // Alt butonlar (Kitap okuma ekranı ile aynı düzen)
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInstagramButton(
                    icon: Icons.note_add,
                    label: 'Not Al',
                    onTap: _showNoteDialog,
                  ),
                  _buildInstagramButton(
                    icon: favoriteStates[currentPageIndex] == true
                        ? Icons.favorite
                        : Icons.favorite_border,
                    label: 'Kaydet',
                    isActive: favoriteStates[currentPageIndex] == true,
                    onTap: _toggleFavorite,
                  ),
                  _buildInstagramButton(
                    icon: Icons.share,
                    label: 'Paylaş',
                    onTap: _shareCurrentPage,
                  ),
                  _buildInstagramButton(
                    icon: isAudioPlaying ? Icons.volume_up : Icons.volume_off,
                    label: 'Ses',
                    isActive: isAudioPlaying,
                    onTap: _playCurrentPageAudio,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kitap okuma ekranındaki buton stili
  Widget _buildInstagramButton({
    required IconData icon,
    required String label,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 28,
            color: isActive ? const Color(0xFFE91E63) : const Color(0xFF4A4A4A),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? const Color(0xFFE91E63) : const Color(0xFF4A4A4A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Background'da sonraki sayfaları preload et
  void _preloadNextPagesInBackground(int currentIndex) {
    // UI'yi etkilememek için async olarak çalıştır
    Future.microtask(() async {
      int startIndex = currentIndex + 1;
      await AssetPreloader.preloadPagesInBackground(
        context: context,
        pages: randomPages,
        startIndex: startIndex,
        count: 20,
      );
    });
  }
}
