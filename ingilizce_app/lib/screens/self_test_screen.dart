import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import '../services/excel_service.dart';
import '../services/audio_service.dart';

class SelfTestScreen extends StatefulWidget {
  const SelfTestScreen({super.key});

  @override
  State<SelfTestScreen> createState() => _SelfTestScreenState();
}

class _SelfTestScreenState extends State<SelfTestScreen>
    with SingleTickerProviderStateMixin {
  List<BookPage> randomPages = [];
  bool isLoading = true;
  late PageController _pageController;
  int currentPageIndex = 0;
  bool isAudioPlaying = false;
  final Set<int> _revealed = {};

  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);
    _scaleAnim = _pulseController.drive(Tween<double>(begin: 0.95, end: 1.05));
    _loadRandomPages();
  }

  Future<void> _loadRandomPages() async {
    try {
      List<Book> allBooks = await ExcelService.loadBooks();
      List<BookPage> allPages = [];
      for (Book book in allBooks) {
        allPages.addAll(book.pages);
      }
      allPages.shuffle();
      setState(() {
        randomPages = allPages;
        isLoading = false;
      });

      // Auto play audio for first entry
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _playCurrentAudio();
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('İçerik yüklenirken hata: $e')),
      );
    }
  }

  Future<void> _playCurrentAudio() async {
    if (randomPages.isEmpty) return;
    final idx = currentPageIndex;
    if (idx < 0 || idx >= randomPages.length) return;
    final path = randomPages[idx].audioPath;
    if (path.isEmpty) return;
    try {
      await AudioService.playAudio(path);
      if (mounted) setState(() => isAudioPlaying = true);
    } catch (_) {}
  }

  void _revealOrHide() {
    setState(() {
      if (_revealed.contains(currentPageIndex)) {
        _revealed.remove(currentPageIndex);
      } else {
        _revealed.add(currentPageIndex);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    AudioService.stopAudio();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 600;
        double frameWidth = isDesktop ? 390 : constraints.maxWidth;
        double frameHeight = isDesktop ? 844 : constraints.maxHeight;

        return Scaffold(
          backgroundColor: const Color(0xFF1A1A1A),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: const [
                  Color(0xFF1A1A1A),
                  Color(0xFF2C2C2C),
                  Color(0xFF3A3A3A),
                  Color(0xFFD4C5B0),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Center(
              child: Container(
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(isDesktop ? 45 : 0),
                  border: isDesktop
                      ? Border.all(color: const Color(0xFF1C1C1E), width: 8)
                      : null,
                  boxShadow: isDesktop
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 60,
                            offset: const Offset(0, 20),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(isDesktop ? 37 : 0),
                  child: Stack(
                    children: [
                      if (isDesktop)
                        Positioned(
                          top: 0,
                          left: frameWidth * 0.3,
                          right: frameWidth * 0.3,
                          child: Container(
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1C1C1E),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                bottomRight: Radius.circular(15),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: isDesktop ? 30 : 0,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildMobileContent(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileContent() {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFB),
      appBar: AppBar(
        title: const Text('Kendini Test Et ❓'),
        backgroundColor: const Color(0xFFFF6584),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
                _revealed.clear();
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
            colors: const [
              Color(0xFFFDFCFB),
              Color(0xFFFFE4EA),
              Color(0xFFFFCBD8),
            ],
          ),
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF4B9CD3)),
              )
            : randomPages.isEmpty
                ? const Center(
                    child: Text(
                      'İçerik bulunamadı',
                      style: TextStyle(fontSize: 18, color: Color(0xFF4A4A4A)),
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
                          _revealed.remove(index); // ensure default hidden
                          _playCurrentAudio();
                        },
                        itemBuilder: (context, index) {
                          return _buildTestCard(randomPages[index], index);
                        },
                      ),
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

  Widget _buildTestCard(BookPage page, int index) {
    final revealed = _revealed.contains(index);
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFFE8E0D0),
            Color(0xFFD0C8B8),
            Color(0xFFB8B0A0),
            Color(0xFFA8A098),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 9,
            child: GestureDetector(
              onTap: _revealOrHide,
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
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: revealed
                        ? Image.asset(
                            page.imagePath,
                            key: const ValueKey('img'),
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
                          )
                        : _buildQuestionCard(),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              height: 76,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.replay_circle_filled,
                    label: 'Sesi Tekrar',
                    onTap: _playCurrentAudio,
                  ),
                  _buildActionButton(
                    icon: revealed ? Icons.visibility_off : Icons.visibility,
                    label: revealed ? 'Gizle' : 'Göster',
                    onTap: _revealOrHide,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF6584),
            Color(0xFFFF7C97),
            Color(0xFFFF98AC),
          ],
        ),
      ),
      child: Center(
        child: AnimatedScale(
          scale: _scaleAnim.value,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                '?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF4A4A4A)),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF4A4A4A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
