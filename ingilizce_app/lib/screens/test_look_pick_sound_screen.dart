import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:ingilizce_app/models/book_page.dart';
import 'package:ingilizce_app/services/audio_service.dart';
import 'package:ingilizce_app/services/excel_service.dart';
import 'package:ingilizce_app/widgets/framed_scaffold.dart';
import 'package:ingilizce_app/widgets/glass_tube_progress.dart';
import 'package:ingilizce_app/widgets/modern_app_bar.dart';

class TestLookPickSoundScreen extends StatefulWidget {
  final bool timed;
  final int perQuestionSeconds;
  final String? categoryTitle;

  const TestLookPickSoundScreen({
    super.key,
    this.timed = false,
    this.perQuestionSeconds = 12,
    this.categoryTitle,
  });

  @override
  State<TestLookPickSoundScreen> createState() => _TestLookPickSoundScreenState();
}

class _TestLookPickSoundScreenState extends State<TestLookPickSoundScreen> {
  final _rand = Random();
  bool _loading = true;
  List<BookPage> _pool = [];
  List<BookPage> _questionPool = []; // Sırayla kullanılacak sorular
  int _qIndex = 0; // 0..19
  late ConfettiController _confetti;

  late BookPage _question;
  late List<BookPage> _choices;
  late int _correctIdx;
  BookPage? _currentCorrect;
  int _score = 0;
  int _timeLeft = 0;
  Timer? _timer;
  int _animKey = 0;
  double _scoreAnimFrom = 0.0;
  bool _firstTry = true;
  final List<BookPage> _redoPages = [];
  bool _inRedo = false;
  int _redoIndex = 0;
  int _initialWrongCount = 0;
  DateTime? _startedAt;
  bool _showWrongX = false;
  Timer? _wrongXTimer;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 1));
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final books = await ExcelService.loadBooks();
    final allPages = <BookPage>[];
    for (final b in books) {
      if (widget.categoryTitle == null || b.title == widget.categoryTitle) {
        allPages.addAll(b.pages);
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
    
    _qIndex = 0;
    _score = 0;
    _redoPages.clear();
    _inRedo = false;
    _redoIndex = 0;
    _initialWrongCount = 0;
    _startedAt = DateTime.now();
    _prepareQuestion();
    setState(() => _loading = false);
    _startTimerIfNeeded();
  }

  void _prepareQuestion() {
    // Sırayla sorular kullanılsın, aynı soru tekrarlanmasın
    if (_qIndex >= _questionPool.length) {
      // Tüm sorular bitti, test sonlandır
      _finishTest();
      return;
    }
    
    _question = _questionPool[_qIndex];
    
    final wrongs = <BookPage>{};
    while (wrongs.length < 3) {
      final candidate = _pool[_rand.nextInt(_pool.length)];
      if (candidate.audioPath != _question.audioPath) {
        wrongs.add(candidate);
      }
    }
    final list = [_question, ...wrongs];
    list.shuffle(_rand);
    _choices = list;
    _correctIdx = _choices.indexOf(_question);
    _animKey++;
    _currentCorrect = _question;
    _firstTry = true;
  }

  void _finishTest() {
    // Test tamamlandı, sonuç ekranına git
    _maybeStartRedoOrFinish();
  }

  void _onPick(int idx) async {
    if (idx == _correctIdx) {
      _confetti.play();
      _scoreAnimFrom = _score / _questionPool.length.toDouble();
      _score++;
      setState(() {
        _qIndex = (_qIndex + 1).clamp(0, _questionPool.length);
      });
      if (_inRedo) {
        _redoIndex++;
        if (_redoIndex >= _redoPages.length) {
          _finishFlow();
          return;
        }
        _prepareRedoQuestion();
      } else {
        if (_qIndex >= _questionPool.length) {
          _maybeStartRedoOrFinish();
          return;
        }
        _prepareQuestion();
        _restartTimerIfNeeded();
      }
    } else {
  // Wrong feedback
  SystemSound.play(SystemSoundType.alert);
  HapticFeedback.mediumImpact();
      if (_firstTry && _currentCorrect != null && !_inRedo) {
        _redoPages.add(_currentCorrect!);
      }
      _firstTry = false;
      _flashWrongOverlay();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yanlış — sıradaki soruya geçildi.')),
      );

      if (_inRedo) {
        _redoIndex++;
        if (_redoIndex >= _redoPages.length) {
          _finishFlow();
          return;
        }
        _prepareRedoQuestion();
      } else {
        setState(() {
          _qIndex = (_qIndex + 1).clamp(0, 20);
        });
        if (_qIndex >= 20) {
          _maybeStartRedoOrFinish();
          return;
        }
        _prepareQuestion();
        _restartTimerIfNeeded();
      }
    }
  }

  void _playChoice(int idx) {
    AudioService.playAudio(_choices[idx].audioPath);
  }

  void _flashWrongOverlay() {
    _wrongXTimer?.cancel();
    setState(() => _showWrongX = true);
    _wrongXTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showWrongX = false);
    });
  }

  void _maybeStartRedoOrFinish() {
    if (_redoPages.isNotEmpty) {
      _initialWrongCount = _redoPages.length;
      _inRedo = true;
      _redoIndex = 0;
      _prepareRedoQuestion();
    } else {
      _finishFlow();
    }
  }

  void _prepareRedoQuestion() {
    final correct = _redoPages[_redoIndex];
    final wrongs = <BookPage>{};
    while (wrongs.length < 3) {
      final candidate = _pool[_rand.nextInt(_pool.length)];
      if (candidate.audioPath != correct.audioPath) {
        wrongs.add(candidate);
      }
    }
    final list = [correct, ...wrongs];
    list.shuffle(_rand);
    _choices = list;
    _correctIdx = _choices.indexOf(correct);
    _currentCorrect = correct;
    _firstTry = true;
    _animKey++;
  }

  void _finishFlow() {
    final duration = _startedAt != null ? DateTime.now().difference(_startedAt!) : Duration.zero;
    final mins = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Özet'),
        content: Text('Süre: $mins:$secs\nDoğru: $_score / 20\nİlk seferde yanlış: $_initialWrongCount'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  void _startTimerIfNeeded() {
    _cancelTimer();
    if (!widget.timed) return;
    _timeLeft = widget.perQuestionSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _qIndex >= 20) {
        t.cancel();
        return;
      }
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        if (_inRedo) {
          _redoIndex++;
          if (_redoIndex >= _redoPages.length) {
            t.cancel();
            _finishFlow();
            return;
          }
          _prepareRedoQuestion();
        } else {
          setState(() {
            _qIndex = (_qIndex + 1).clamp(0, 20);
          });
          if (_qIndex >= 20) {
            t.cancel();
            _maybeStartRedoOrFinish();
            return;
          }
          _prepareQuestion();
          _timeLeft = widget.perQuestionSeconds;
        }
      }
    });
  }

  void _restartTimerIfNeeded() {
    if (!widget.timed) return;
    _startTimerIfNeeded();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _confetti.dispose();
    _cancelTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => Scaffold(
        appBar: ModernAppBar(
          title: 'Soru ${_qIndex + 1} / 20',
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text('Skor: $_score', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            if (widget.timed)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text('⏱ $_timeLeft sn', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        backgroundColor: const Color(0xFFfde7b5),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF8B7355), width: 1),
                            ),
                            child: const Text(
                              'Görsele bak, doğru sesi bul',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Question progress bar removed per request; keeping only score bar
                          // Score progress (glass tube)
                          GlassTubeProgress(
                            begin: _scoreAnimFrom,
                            end: _score / 20.0,
                            duration: const Duration(milliseconds: 500),
                            height: 14,
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            flex: 6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                transitionBuilder: (child, anim) {
                                  final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
                                  return FadeTransition(
                                    opacity: curved,
                                    child: ScaleTransition(
                                      scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Image.asset(
                                  _question.imagePath,
                                  key: ValueKey(_animKey),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                           const SizedBox(height: 12),
                          // 2x2 grid of audio play buttons
                          Expanded(
                            flex: 2,
                            child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 4,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 4.5, // daha düşük ses butonları
                            ),
                            itemBuilder: (context, i) {
                              return ElevatedButton.icon(
                                onPressed: () => _playChoice(i),
                                icon: const Icon(Icons.volume_up),
                                label: Text('Sesi Dinle ${i + 1}'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF6584),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            },
                          ),
                          ),
                          const SizedBox(height: 10),
                          // 2x2 grid of answer buttons
                          Expanded(
                            flex: 2,
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 4,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 6,
                                crossAxisSpacing: 6,
                                childAspectRatio: 4.5, // daha düşük cevap butonları
                              ),
                              itemBuilder: (context, i) {
                                return OutlinedButton(
                                  onPressed: () => _onPick(i),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFF8B7355)),
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text('Cevap ${i + 1}'),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
                  // Wrong overlay X
                  IgnorePointer(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _showWrongX ? 1 : 0,
                      child: Center(
                        child: Transform.scale(
                          scale: _showWrongX ? 1.0 : 0.9,
                          child: Icon(
                            Icons.close_rounded,
                            size: 140,
                            color: Colors.red.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
