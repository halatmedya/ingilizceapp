import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import '../services/audio_service.dart';
import '../widgets/animated_image_loading.dart';

class AssetPreloader {
  static final Map<String, bool> _preloadedBooks = {};
  static final Map<String, List<BookPage>> _preloadedPages = {};

  // Kitap için asset'leri preload et
  static Future<void> preloadBookAssets({
    required BuildContext context,
    required Book book,
    required Function(String status, double progress) onProgress,
  }) async {
    String bookKey = book.title;
    
    if (_preloadedBooks[bookKey] == true) {
      onProgress('Kitap zaten hazır!', 1.0);
      return;
    }

    try {
      onProgress('Hazırlanıyor...', 0.1);
      
      List<String> imagePaths = [];
      List<String> audioPaths = [];
      
      for (BookPage page in book.pages) {
        if (page.imagePath.isNotEmpty) {
          imagePaths.add(page.imagePath);
        }
        if (page.audioPath.isNotEmpty) {
          audioPaths.add(page.audioPath);
        }
      }
      
      onProgress('Görseller yükleniyor...', 0.2);
      
      // Görselleri preload et
      for (int i = 0; i < imagePaths.length; i++) {
        try {
          await rootBundle.load(imagePaths[i]);
          await precacheImage(AssetImage(imagePaths[i]), context);
          
          double imageProgress = (i + 1) / imagePaths.length * 0.5; // %50'lik dilim (daha az yer veriyoruz)
          onProgress('Görseller yükleniyor... (${i + 1}/${imagePaths.length})', 0.2 + imageProgress);
          
          // Her 3 resimde bir kısa bekleme
          if ((i + 1) % 3 == 0) {
            await Future.delayed(const Duration(milliseconds: 30));
          }
        } catch (e) {
          debugPrint('Resim yüklenemedi: ${imagePaths[i]} - $e');
        }
      }
      
      onProgress('Sesler yükleniyor...', 0.7);
      
      // Ses dosyalarını gerçek anlamda preload et
      for (int i = 0; i < audioPaths.length; i++) {
        try {
          bool success = await AudioService.preloadAudio(audioPaths[i]);
          
          double audioProgress = (i + 1) / audioPaths.length * 0.3; // %30'luk dilim
          onProgress('Sesler yükleniyor... (${i + 1}/${audioPaths.length})', 0.7 + audioProgress);
          
          if (success) {
            debugPrint('Ses başarıyla preload edildi: ${audioPaths[i]}');
          }
        } catch (e) {
          debugPrint('Ses preload hatası: ${audioPaths[i]} - $e');
        }
      }
      
      _preloadedBooks[bookKey] = true;
      _preloadedPages[bookKey] = book.pages;
      onProgress('Tamamlandı!', 1.0);
      
    } catch (e) {
      onProgress('Hata oluştu, devam ediliyor...', 1.0);
      debugPrint('Preload hatası: $e');
    }
  }

  // Keşfet ekranı için background preloading
  static Future<void> preloadPagesInBackground({
    required BuildContext context,
    required List<BookPage> pages,
    required int startIndex,
    int count = 20,
  }) async {
    try {
      int endIndex = (startIndex + count).clamp(0, pages.length);
      
      for (int i = startIndex; i < endIndex; i++) {
        if (i >= pages.length) break;
        
        BookPage page = pages[i];
        
        // Görseli preload et
        if (page.imagePath.isNotEmpty) {
          try {
            await rootBundle.load(page.imagePath);
            await precacheImage(AssetImage(page.imagePath), context);
          } catch (e) {
            debugPrint('Background preload failed for image: ${page.imagePath}');
          }
        }
        
        // Ses dosyasını preload et
        if (page.audioPath.isNotEmpty) {
          try {
            await AudioService.preloadAudio(page.audioPath);
          } catch (e) {
            debugPrint('Background audio preload failed: ${page.audioPath}');
          }
        }
        
        // Her 2 dosyada bir kısa bekleme (UI'yi etkilemesin)
        if ((i - startIndex + 1) % 2 == 0) {
          await Future.delayed(const Duration(milliseconds: 10));
        }
      }
    } catch (e) {
      debugPrint('Background preload error: $e');
    }
  }

  // Test için asset'leri preload et
  static Future<void> preloadTestAssets({
    required BuildContext context,
    required List<BookPage> testPages,
    required Function(String status, double progress) onProgress,
  }) async {
    try {
      onProgress('Test hazırlanıyor...', 0.1);
      
      List<String> imagePaths = [];
      List<String> audioPaths = [];
      
      for (BookPage page in testPages) {
        if (page.imagePath.isNotEmpty) {
          imagePaths.add(page.imagePath);
        }
        if (page.audioPath.isNotEmpty) {
          audioPaths.add(page.audioPath);
        }
      }
      
      onProgress('Test görselleri yükleniyor...', 0.2);
      
      // Test görsellerini preload et
      for (int i = 0; i < imagePaths.length; i++) {
        try {
          await rootBundle.load(imagePaths[i]);
          await precacheImage(AssetImage(imagePaths[i]), context);
          
          double imageProgress = (i + 1) / imagePaths.length * 0.6;
          onProgress('Test görselleri yükleniyor... (${i + 1}/${imagePaths.length})', 0.2 + imageProgress);
          
        } catch (e) {
          debugPrint('Test resmi yüklenemedi: ${imagePaths[i]} - $e');
        }
      }
      
      onProgress('Test sesleri kontrol ediliyor...', 0.8);
      
      // Test seslerini kontrol et
      for (int i = 0; i < audioPaths.length; i++) {
        try {
          await rootBundle.load(audioPaths[i]);
          
          double audioProgress = (i + 1) / audioPaths.length * 0.2;
          onProgress('Test sesleri kontrol ediliyor... (${i + 1}/${audioPaths.length})', 0.8 + audioProgress);
          
        } catch (e) {
          debugPrint('Test ses dosyası bulunamadı: ${audioPaths[i]} - $e');
        }
      }
      
      onProgress('Test hazır!', 1.0);
      
    } catch (e) {
      onProgress('Hata oluştu, test başlatılıyor...', 1.0);
      debugPrint('Test preload hatası: $e');
    }
  }

  // Cache'i temizle
  static void clearCache() {
    _preloadedBooks.clear();
    _preloadedPages.clear();
  }
}

// Loading dialog widget
class PreloadingDialog extends StatefulWidget {
  final Future<void> Function(Function(String, double)) preloadFunction;
  final String title;
  final bool isExplore;
  final bool isTest;
  
  const PreloadingDialog({
    super.key,
    required this.preloadFunction,
    this.title = 'Yükleniyor...',
    this.isExplore = false,
    this.isTest = false,
  });

  @override
  State<PreloadingDialog> createState() => _PreloadingDialogState();
}

class _PreloadingDialogState extends State<PreloadingDialog>
    with TickerProviderStateMixin {
  String status = 'Başlatılıyor...';
  double progress = 0.0;

  @override
  void initState() {
    super.initState();
    _startPreloading();
  }

  Future<void> _startPreloading() async {
    await widget.preloadFunction((String newStatus, double newProgress) {
      if (mounted) {
        setState(() {
          status = newStatus;
          progress = newProgress;
        });
      }
    });
    
    if (mounted) {
      // Animasyonun tamamlanması için kısa bekleme
      await Future.delayed(const Duration(milliseconds: 500));
      // AnimatedImageLoading kendisi kapanacağı için burada kapatmıyoruz
    }
  }

  @override
  void dispose() {
    // Animation controller'lar AnimatedImageLoading'de yönetiliyor
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isExplore) {
      return const AnimatedImageLoading(
        title: 'Keşfetmeye Hazırlanıyor...',
        isExplore: true,
        isTest: false,
      );
    } else if (widget.isTest) {
      return const AnimatedImageLoading(
        title: 'Test Hazırlanıyor...',
        isExplore: false,
        isTest: true,
      );
    } else {
      return const AnimatedImageLoading(
        title: 'Kitap Hazırlanıyor...',
        isExplore: false,
        isTest: false,
      );
    }
  }
}
