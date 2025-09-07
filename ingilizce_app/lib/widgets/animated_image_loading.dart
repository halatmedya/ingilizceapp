import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/framed_scaffold.dart';

class AnimatedImageLoading extends StatefulWidget {
  final String title;
  final bool isExplore;
  final bool isTest;
  final Function(String status, double progress)? onProgress;
  
  const AnimatedImageLoading({
    super.key,
    required this.title,
    this.isExplore = false,
    this.isTest = false,
    this.onProgress,
  });

  @override
  State<AnimatedImageLoading> createState() => _AnimatedImageLoadingState();
}

class _AnimatedImageLoadingState extends State<AnimatedImageLoading>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _textController;
  late AnimationController _iconController;
  late Animation<double> _progressAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _iconRotateAnimation;
  late Animation<double> _iconScaleAnimation;
  
  double _progress = 0.0;
  bool _showSecondText = false;
  String _currentText = '';
  String _turkishText = '';
  String _englishText = '';

  @override
  void initState() {
    super.initState();
    
    _progressController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeInOut),
    );
    
    _iconRotateAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOut),
    );
    
    _iconScaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOut),
    );
    
    _setupTexts();
    _startLoading();
  }

  void _setupTexts() {
    if (widget.isExplore) {
      _turkishText = 'İngilizcenin eğlenceli dünyasını keşfetmeye hazırmısın?';
      _englishText = 'Are you ready to discover the fun world of English?';
    } else if (widget.isTest) {
      _turkishText = 'Kendini test etmeye hazırmısın soruları doğru cevapla puanlı topla...';
      _englishText = 'Are you ready to test yourself? Answer the questions correctly and collect points...';
    } else {
      _turkishText = 'Görseller yükleniyor lütfen bekle...';
      _englishText = 'Images are loading, please wait...';
    }
    
    _currentText = _turkishText;
  }

  void _startLoading() {
    // İlk metni göster
    _textController.forward();
    
    // Progress animasyonu
    _progressAnimation.addListener(() {
      if (mounted) {
        setState(() {
          _progress = _progressAnimation.value;
        });
        widget.onProgress?.call(_currentText, _progress);
      }
    });
    
    // Progress'i başlat
    _progressController.forward();
    
    // Yarıda metni değiştir
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        _textController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _currentText = _englishText;
              _showSecondText = true;
            });
            _textController.forward();
          }
        });
      }
    });
    
    // Loading tamamlandığında kapat
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            Navigator.of(context).pop(true);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _textController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  Color get _primaryColor {
    if (widget.isExplore) {
      return const Color(0xFF4CAF50);
    } else if (widget.isTest) {
      return const Color(0xFF6C63FF);
    } else {
      return const Color(0xFF2196F3);
    }
  }

  Color get _secondaryColor {
    if (widget.isExplore) {
      return const Color(0xFF2E7D32);
    } else if (widget.isTest) {
      return const Color(0xFF8B5FFF);
    } else {
      return const Color(0xFF1976D2);
    }
  }

  IconData get _iconData {
    if (widget.isExplore) {
      return Icons.explore;
    } else if (widget.isTest) {
      return Icons.quiz;
    } else {
      return Icons.collections;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: FramedScaffold(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFFfde7b5),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_primaryColor, _secondaryColor],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animasyonlu ikon
                          AnimatedBuilder(
                            animation: _iconController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _iconScaleAnimation.value,
                                child: Transform.rotate(
                                  angle: _iconRotateAnimation.value * 0.1,
                                  child: Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.2),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.5),
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      _iconData,
                                      color: Colors.white,
                                      size: 70,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          const SizedBox(height: 50),
                          
                          // Animasyonlu metin
                          Container(
                            height: 120,
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Center(
                              child: FadeTransition(
                                opacity: _textFadeAnimation,
                                child: Text(
                                  _currentText,
                                  style: TextStyle(
                                    fontSize: _showSecondText ? 22 : 26,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // Güzel loading noktaları
                          SizedBox(
                            width: 80,
                            height: 20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(4, (index) {
                                return AnimatedBuilder(
                                  animation: _iconController,
                                  builder: (context, child) {
                                    final delay = index * 0.2;
                                    final value = (_iconController.value + delay) % 1.0;
                                    final scale = 0.5 + 0.5 * (1 - (value - 0.5).abs() * 2).clamp(0.0, 1.0);
                                    final opacity = 0.3 + 0.7 * scale;
                                    
                                    return Transform.scale(
                                      scale: scale,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(opacity),
                                          borderRadius: BorderRadius.circular(6),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.3),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Progress alanı
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        // Progress yüzdesi
                        Text(
                          '${(_progress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Progress bar
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: Colors.white.withOpacity(0.3),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: Stack(
                              children: [
                                LinearProgressIndicator(
                                  value: _progress,
                                  backgroundColor: Colors.transparent,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                                // Işıltı efekti
                                AnimatedBuilder(
                                  animation: _progressController,
                                  builder: (context, child) {
                                    return Positioned(
                                      left: _progress * MediaQuery.of(context).size.width * 0.6 - 20,
                                      child: Container(
                                        width: 40,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white.withOpacity(0.0),
                                              Colors.white.withOpacity(0.8),
                                              Colors.white.withOpacity(0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}
