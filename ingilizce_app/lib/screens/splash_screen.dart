import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import '../services/excel_service.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _progressController;
  late Animation<double> _logoAnimation;
  late Animation<double> _progressAnimation;

  String loadingText = 'Yükleniyor...';
  double progress = 0.0;
  bool isComplete = false;

  @override
  void initState() {
    super.initState();
    
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeInOut,
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );

    _logoController.forward();
    _startPreloading();
  }

  Future<void> _startPreloading() async {
    try {
      setState(() {
        loadingText = 'Kitaplar yükleniyor...';
        progress = 0.1;
      });
      _progressController.forward();

      // Excel verilerini yükle
      List<Book> books = await ExcelService.loadBooks();
      
      setState(() {
        loadingText = 'Görseller hazırlanıyor...';
        progress = 0.3;
      });

      // Tüm resimleri topla
      List<String> allImagePaths = [];
      List<String> allAudioPaths = [];
      
      for (Book book in books) {
        for (BookPage page in book.pages) {
          if (page.imagePath.isNotEmpty) {
            allImagePaths.add(page.imagePath);
          }
          if (page.audioPath.isNotEmpty) {
            allAudioPaths.add(page.audioPath);
          }
        }
      }

      // Ana ekran butonlarının resimlerini ekle
      allImagePaths.addAll([
        'assets/Kategoriler.webp',
        'assets/Kesfet.webp',
        'assets/Kendini Test Et.webp',
        'assets/Ara.webp',
        'assets/Favoriler.webp',
        'assets/arkaplan.png',
      ]);

      setState(() {
        loadingText = 'Görseller yükleniyor...';
        progress = 0.4;
      });

      // Resimleri preload et
      await _preloadImages(allImagePaths);

      setState(() {
        loadingText = 'Sesler hazırlanıyor...';
        progress = 0.8;
      });

      // Ses dosyalarını kontrol et (tam yükleme yapmadan)
      await _checkAudioFiles(allAudioPaths);

      setState(() {
        loadingText = 'Tamamlanıyor...';
        progress = 1.0;
      });

      // Kısa bir bekleme
      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        isComplete = true;
      });

      // Ana ekrana geç
      await Future.delayed(const Duration(milliseconds: 300));
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }

    } catch (e) {
      setState(() {
        loadingText = 'Hata oluştu, devam ediliyor...';
        progress = 1.0;
      });
      
      await Future.delayed(const Duration(milliseconds: 1000));
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  Future<void> _preloadImages(List<String> imagePaths) async {
    int totalImages = imagePaths.length;
    int loadedImages = 0;

    for (String imagePath in imagePaths) {
      try {
        // Asset'i binary olarak yükle
        await rootBundle.load(imagePath);
        
        // UI preload da yap
        if (mounted) {
          await precacheImage(AssetImage(imagePath), context);
        }
        
        loadedImages++;
        
        if (mounted) {
          setState(() {
            double imageProgress = (loadedImages / totalImages) * 0.4; // %40'lık dilim
            progress = 0.4 + imageProgress;
            loadingText = 'Görseller yükleniyor... ($loadedImages/$totalImages)';
          });
        }

        // Her 5 resimde bir kısa bekleme (UI'nin donmaması için)
        if (loadedImages % 5 == 0) {
          await Future.delayed(const Duration(milliseconds: 50));
        }
        
      } catch (e) {
        // Hatalı dosyaları atla
        debugPrint('Resim yüklenemedi: $imagePath - $e');
        loadedImages++;
      }
    }
  }

  Future<void> _checkAudioFiles(List<String> audioPaths) async {
    int totalAudio = audioPaths.length;
    int checkedAudio = 0;

    for (String audioPath in audioPaths) {
      try {
        // Sadece dosyanın var olup olmadığını kontrol et
        await rootBundle.load(audioPath);
        checkedAudio++;
        
        if (mounted) {
          setState(() {
            double audioProgress = (checkedAudio / totalAudio) * 0.2; // %20'lik dilim
            progress = 0.8 + audioProgress;
            loadingText = 'Sesler kontrol ediliyor... ($checkedAudio/$totalAudio)';
          });
        }

        // Her 10 ses dosyasında bir kısa bekleme
        if (checkedAudio % 10 == 0) {
          await Future.delayed(const Duration(milliseconds: 30));
        }
        
      } catch (e) {
        // Hatalı dosyaları atla
        debugPrint('Ses dosyası bulunamadı: $audioPath - $e');
        checkedAudio++;
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C63FF),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6C63FF),
              const Color(0xFF8B5FFF),
              const Color(0xFFB45EFF),
              const Color(0xFFE55DFF),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo ve başlık
              ScaleTransition(
                scale: _logoAnimation,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 60,
                    color: Color(0xFF6C63FF),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              FadeTransition(
                opacity: _logoAnimation,
                child: const Text(
                  'İngilizce Öğrenme',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              
              const SizedBox(height: 60),
              
              // Progress bar
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return Container(
                    width: 280,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Loading text
                        Text(
                          loadingText,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Progress bar
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: Colors.white.withOpacity(0.2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isComplete ? Colors.green : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 10),
                        
                        // Progress percentage
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white60,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 40),
              
              // Loading animation
              if (!isComplete)
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              
              // Success icon
              if (isComplete)
                ScaleTransition(
                  scale: _progressAnimation,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 30,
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
