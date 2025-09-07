import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:ingilizce_app/models/book_page.dart';
import 'package:ingilizce_app/services/audio_service.dart';
import 'package:ingilizce_app/services/excel_service.dart';
import 'package:ingilizce_app/widgets/framed_scaffold.dart';
import 'package:ingilizce_app/widgets/modern_app_bar.dart';

class TestListenRevealImageScreen extends StatefulWidget {
  final bool timed;
  final int perQuestionSeconds;
  final String? categoryTitle;

  const TestListenRevealImageScreen({
    super.key,
    this.timed = false,
    this.perQuestionSeconds = 12,
    this.categoryTitle,
  });

  @override
  State<TestListenRevealImageScreen> createState() => _TestListenRevealImageScreenState();
}

class _TestListenRevealImageScreenState extends State<TestListenRevealImageScreen>
    with TickerProviderStateMixin {
  final _rand = Random();
  bool _loading = true;
  List<BookPage> _pool = [];
  List<BookPage> _questionPool = []; // Sırayla kullanılacak sorular
  int _qIndex = 0; // 0..19
  late ConfettiController _confetti;

  BookPage? _currentQuestion;
  int _score = 0;
  int _timeLeft = 0;
  Timer? _timer;
  bool _firstTry = true;
  final List<BookPage> _redoPages = [];
  bool _inRedo = false;
  int _redoIndex = 0;
  int _initialWrongCount = 0;
  DateTime? _startedAt;
  bool _showWrongX = false;
  Timer? _wrongXTimer;

  // Görsel açma animasyonu için
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isRevealed = false;
  bool _canReveal = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _load();
  }

  @override
  void dispose() {
    _confetti.dispose();
    _flipController.dispose();
    _timer?.cancel();
    _wrongXTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final books = await ExcelService.loadBooks();
    List<BookPage> allPages = [];
    
    for (var book in books) {
      if (widget.categoryTitle == null || 
          widget.categoryTitle == 'Hepsi' || 
          book.title == widget.categoryTitle) {
        allPages.addAll(book.pages);
      }
    }
    
    allPages.shuffle(_rand);
    
    // Maksimum 20 soru veya mevcut içerik sayısı kadar
    int maxQuestions = allPages.length < 20 ? allPages.length : 20;
    _pool = allPages.take(maxQuestions * 4).toList(); // Yanlış cevaplar için extra
    _questionPool = allPages.take(maxQuestions).toList(); // Sadece sorular
    
    // İlk birkaç sesin preload edilmesi yeterli - arka planda devam eder
    List<String> firstAudios = _questionPool
        .take(5) // İlk 5 ses dosyası
        .where((page) => page.audioPath.isNotEmpty)
        .map((page) => page.audioPath)
        .toList();
    
    if (firstAudios.isNotEmpty) {
      debugPrint('Test için ilk ${firstAudios.length} ses dosyası preload ediliyor...');
      await AudioService.preloadMultipleAudios(firstAudios);
      debugPrint('İlk ses dosyaları preload tamamlandı!');
      
      // Diğer sesler arka planda preload edilsin
      List<String> remainingAudios = _questionPool
          .skip(5)
          .where((page) => page.audioPath.isNotEmpty)
          .map((page) => page.audioPath)
          .toList();
      
      if (remainingAudios.isNotEmpty) {
        AudioService.preloadMultipleAudios(remainingAudios).then((_) {
          debugPrint('Kalan ses dosyaları arka planda preload tamamlandı!');
        });
      }
    }
    
    setState(() {
      _loading = false;
    });
    
    _nextQuestion();
  }

  void _nextQuestion() {
    if (_qIndex >= _questionPool.length) {
      _finishTest();
      return;
    }

    _currentQuestion = _inRedo ? _redoPages[_redoIndex] : _questionPool[_qIndex];
    
    setState(() {
      _isRevealed = false;
      _canReveal = false;
    });
    
    _flipController.reset();
    
    if (widget.timed) {
      _timeLeft = widget.perQuestionSeconds;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _timeLeft--;
        });
        if (_timeLeft <= 0) {
          timer.cancel();
          _onTimeUp();
        }
      });
    }

    // Ses otomatik çalsın
    _playCurrentAudio();
  }

  Future<void> _playCurrentAudio() async {
    if (_currentQuestion?.audioPath.isNotEmpty == true) {
      try {
        await AudioService.playAudio(_currentQuestion!.audioPath);
        setState(() {
          _canReveal = true; // Ses bittikten sonra açabilir
        });
      } catch (e) {
        debugPrint('Ses çalma hatası: $e');
        setState(() {
          _canReveal = true;
        });
      }
    } else {
      setState(() {
        _canReveal = true;
      });
    }
  }

  void _revealImage() {
    if (!_canReveal || _isRevealed) return;
    
    setState(() {
      _isRevealed = true;
    });
    
    _flipController.forward().then((_) {
      // Görsel açıldıktan 2 saniye sonra otomatik geç
      Timer(const Duration(seconds: 2), () {
        _onCorrect();
      });
    });
  }

  void _onCorrect() {
    _timer?.cancel();
    
    if (_firstTry) {
      _score += 5;
    } else {
      _score += 2;
    }
    
    HapticFeedback.lightImpact();
    _confetti.play();

    Timer(const Duration(milliseconds: 1200), () {
      if (_inRedo) {
        _redoIndex++;
        if (_redoIndex >= _redoPages.length) {
          _inRedo = false;
          _redoIndex = 0;
        }
      } else {
        _qIndex++;
      }
      _firstTry = true;
      _nextQuestion();
    });
  }

  void _onTimeUp() {
    if (!_firstTry) {
      _redoPages.add(_currentQuestion!);
      _initialWrongCount++;
    }
    
    setState(() {
      _showWrongX = true;
    });
    
    _wrongXTimer?.cancel();
    _wrongXTimer = Timer(const Duration(milliseconds: 800), () {
      setState(() {
        _showWrongX = false;
      });
    });

    _firstTry = false;
    
    Timer(const Duration(milliseconds: 1200), () {
      if (_inRedo) {
        _redoIndex++;
        if (_redoIndex >= _redoPages.length) {
          _inRedo = false;
          _redoIndex = 0;
        }
      } else {
        _qIndex++;
      }
      _firstTry = true;
      _nextQuestion();
    });
  }

  void _finishTest() {
    final duration = _startedAt != null 
        ? DateTime.now().difference(_startedAt!).inSeconds 
        : 0;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Test Tamamlandı!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Puanınız: $_score'),
            if (duration > 0) Text('Süre: ${duration}s'),
            if (_initialWrongCount > 0) 
              Text('Yanlış: $_initialWrongCount'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kapat'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Ana Menü'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => Scaffold(
        appBar: const ModernAppBar(
          title: 'Ses Dinle - Görsel Aç',
        ),
        backgroundColor: const Color(0xFFE1F5FE),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  Column(
                    children: [
                      // Üst bilgi çubuğu
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Soru ${_qIndex + 1}/20',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            if (widget.timed)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _timeLeft <= 3 ? Colors.red : const Color(0xFF8E24AA),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  '$_timeLeft s',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Progress bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.grey[300],
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (_qIndex) / 20,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: const Color(0xFF8E24AA),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Ana görsel alanı
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          child: Center(
                            child: GestureDetector(
                              onTap: _revealImage,
                              child: AnimatedBuilder(
                                animation: _flipAnimation,
                                builder: (context, child) {
                                  final isShowingFront = _flipAnimation.value < 0.5;
                                  
                                  return Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.001)
                                      ..rotateY(_flipAnimation.value * 3.14159),
                                    child: isShowingFront 
                                        ? _buildQuestionCard()
                                        : Transform(
                                            alignment: Alignment.center,
                                            transform: Matrix4.identity()..rotateY(3.14159),
                                            child: _buildAnswerCard(),
                                          ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Alt kontroller
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _playCurrentAudio,
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Tekrar Dinle'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8E24AA),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                              ),
                            ),
                            
                            if (_canReveal && !_isRevealed)
                              ElevatedButton.icon(
                                onPressed: _revealImage,
                                icon: const Icon(Icons.visibility),
                                label: const Text('Açığa Çıkar'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4CAF50),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Confetti
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confetti,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      numberOfParticles: 25,
                      colors: const [
                        Colors.pink,
                        Colors.orange,
                        Colors.purple,
                        Colors.blue,
                        Colors.green,
                      ],
                    ),
                  ),

                  // Yanlış X işareti
                  if (_showWrongX)
                    Positioned.fill(
                      child: Container(
                        color: Colors.red.withOpacity(0.3),
                        child: const Center(
                          child: Icon(
                            Icons.close,
                            size: 120,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      width: 300,
      height: 450,  // 400'den 450'ye artırdık
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8E24AA),
            Color(0xFF3F51B5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Animasyonlu soru işareti
          Positioned.fill(
            child: Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(seconds: 2),
                tween: Tween<double>(begin: 0.8, end: 1.2),
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: const Icon(
                      Icons.help_outline,
                      size: 120,
                      color: Colors.white,
                    ),
                  );
                },
                onEnd: () {
                  // Animasyon tekrar başlasın
                  setState(() {});
                },
              ),
            ),
          ),
          
          // Alt yazı
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Text(
              _canReveal ? 'Tıklayarak açığa çıkar!' : 'Sesi dinleyin...',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Shine efekti
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.white.withOpacity(0.1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard() {
    return Container(
      width: 300,
      height: 450,  // 400'den 450'ye artırdık
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _currentQuestion?.imagePath.isNotEmpty == true
            ? Image.asset(
                _currentQuestion!.imagePath,
                fit: BoxFit.cover,
              )
            : const Center(
                child: Text(
                  'Görsel Bulunamadı',
                  style: TextStyle(fontSize: 18),
                ),
              ),
      ),
    );
  }
}
