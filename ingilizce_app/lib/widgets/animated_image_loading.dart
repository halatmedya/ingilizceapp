import 'dart:async';
import 'dart:math' as math;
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
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _particleController;
  
  late Animation<double> _progressAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _iconRotateAnimation;
  late Animation<double> _iconScaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  late Animation<double> _particleAnimation;
  
  double _progress = 0.0;
  bool _showSecondText = false;
  String _currentText = '';
  String _turkishText = '';
  String _englishText = '';

  @override
  void initState() {
    super.initState();
    
    // Controllers
    _progressController = AnimationController(
      duration: const Duration(seconds: 8), // 8 saniye minimum süre
      vsync: this,
    );
    
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _iconController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _waveController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    // Animations
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeInOut),
    );
    
    _iconRotateAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.linear),
    );
    
    _iconScaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticInOut),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.linear),
    );
    
    _particleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _particleController, curve: Curves.easeInOut),
    );
    
    _setupTexts();
    _startLoading();
  }

  void _setupTexts() {
    if (widget.isExplore) {
      _turkishText = 'İngilizcenin eğlenceli dünyasını keşfetmeye hazırmısın?';
      _englishText = 'Are you ready to discover the fun world of English?';
    } else if (widget.isTest) {
      _turkishText = 'Kendini test etmeye hazırmısın ? Soruları doğru cevapla , puanları topla ...';
      _englishText = 'Are you ready to test yourself? Answer the questions correctly and collect points...';
    } else {
      _turkishText = 'Görseller yükleniyor lütfen bekle...';
      _englishText = 'Images are loading, please wait...';
    }
    
    _currentText = _turkishText;
  }

  void _startLoading() {
    _textController.forward();
    
    _progressAnimation.addListener(() {
      if (mounted) {
        setState(() {
          _progress = _progressAnimation.value;
        });
        widget.onProgress?.call(_currentText, _progress);
      }
    });
    
    _progressController.forward();
    
    Timer(const Duration(seconds: 4), () { // Yarısında metni değiştir (4 saniye)
      if (mounted) {
        _textController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _showSecondText = true;
              _currentText = _englishText;
            });
            _textController.forward();
          }
        });
      }
    });
    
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
    _pulseController.dispose();
    _waveController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Color _getThemeColor() {
    if (widget.isExplore) {
      return const Color(0xFF00C2A8);
    } else if (widget.isTest) {
      return const Color(0xFFFF6584);
    } else {
      return const Color(0xFF6C63FF);
    }
  }

  IconData _getThemeIcon() {
    if (widget.isExplore) {
      return Icons.explore;
    } else if (widget.isTest) {
      return Icons.quiz;
    } else {
      return Icons.book;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _getThemeColor();
    final themeIcon = _getThemeIcon();
    
    return FramedScaffold(
      builder: (context) => Scaffold(
        backgroundColor: Colors.black87,
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [
                themeColor.withOpacity(0.1),
                Colors.black87,
                Colors.black,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Animated particles background
              ...List.generate(20, (index) => _buildParticle(index, themeColor)),
              
              // Wave effect
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: WavePainter(_waveAnimation.value, themeColor),
                    size: MediaQuery.of(context).size,
                  );
                },
              ),
              
              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rotating and scaling icon
                    AnimatedBuilder(
                      animation: Listenable.merge([_iconRotateAnimation, _iconScaleAnimation]),
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _iconRotateAnimation.value,
                          child: Transform.scale(
                            scale: _iconScaleAnimation.value,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    themeColor.withOpacity(0.8),
                                    themeColor.withOpacity(0.3),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: themeColor.withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                themeIcon,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 50),
                    
                    // Pulsing progress circle
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: Stack(
                              children: [
                                // Background circle
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: themeColor.withOpacity(0.3),
                                      width: 3,
                                    ),
                                  ),
                                ),
                                // Progress circle
                                AnimatedBuilder(
                                  animation: _progressAnimation,
                                  builder: (context, child) {
                                    return SizedBox(
                                      width: 120,
                                      height: 120,
                                      child: CircularProgressIndicator(
                                        value: _progressAnimation.value,
                                        strokeWidth: 6,
                                        valueColor: AlwaysStoppedAnimation<Color>(themeColor),
                                        backgroundColor: Colors.transparent,
                                      ),
                                    );
                                  },
                                ),
                                // Percentage text
                                Center(
                                  child: AnimatedBuilder(
                                    animation: _progressAnimation,
                                    builder: (context, child) {
                                      return Text(
                                        '${(_progressAnimation.value * 100).toInt()}%',
                                        style: TextStyle(
                                          color: themeColor,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 50),
                    
                    // Animated text
                    AnimatedBuilder(
                      animation: _textFadeAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _textFadeAnimation.value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              _currentText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticle(int index, Color color) {
    final delay = index * 0.1;
    return AnimatedBuilder(
      animation: _particleAnimation,
      builder: (context, child) {
        final progress = (_particleAnimation.value + delay) % 1.0;
        final size = MediaQuery.of(context).size;
        final x = (math.sin(progress * 2 * math.pi + index) + 1) / 2 * size.width;
        final y = (math.cos(progress * 2 * math.pi + index * 0.7) + 1) / 2 * size.height;
        final opacity = (math.sin(progress * math.pi) * 0.5).clamp(0.0, 1.0);
        
        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.6),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  final double progress;
  final Color color;

  WavePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    final waveLength = size.width / 2;
    final amplitude = 30;

    for (int i = 0; i < 3; i++) {
      path.reset();
      final offsetY = size.height * 0.3 + i * 60;
      final phaseShift = progress * 2 * math.pi + i * math.pi / 3;

      path.moveTo(0, offsetY);
      
      for (double x = 0; x <= size.width; x += 1) {
        final y = offsetY + amplitude * math.sin((x / waveLength) * 2 * math.pi + phaseShift);
        path.lineTo(x, y);
      }
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => progress != oldDelegate.progress;
}
