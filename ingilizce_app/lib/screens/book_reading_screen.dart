import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/book.dart';
import '../models/book_page.dart';
import '../services/audio_service.dart';
import '../services/favorites_service.dart';
import '../services/notes_service.dart';
import '../services/progress_service.dart';
import '../widgets/framed_scaffold.dart';

class BookReadingScreen extends StatefulWidget {
  final Book book;
  final int? initialPageIndex;

  const BookReadingScreen({
    super.key,
    required this.book,
    this.initialPageIndex,
  });

  @override
  State<BookReadingScreen> createState() => _BookReadingScreenState();
}

class _BookReadingScreenState extends State<BookReadingScreen> {
  late PageController _pageController;
  int currentPageIndex = 0;
  bool isAudioPlaying = false;
  Map<int, bool> favoriteStates = {};
  final TextEditingController _noteController = TextEditingController();
  String? _existingNote;

  @override
  void initState() {
    super.initState();
    currentPageIndex = widget.initialPageIndex ?? 0;
    _pageController = PageController(initialPage: currentPageIndex);
    _loadFavoriteStates();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _maybeLoadProgress();
      await _loadExistingNoteForCurrent();
      if (widget.book.pages.isNotEmpty) {
        await _playCurrentPageAudio();
      }
    });
  }

  Future<void> _loadFavoriteStates() async {
    for (int i = 0; i < widget.book.pages.length; i++) {
      bool isFav = await FavoritesService.isFavorite(widget.book.title, i);
      favoriteStates[i] = isFav;
    }
    if (mounted) setState(() {});
  }

  Future<void> _maybeLoadProgress() async {
    if (widget.initialPageIndex == null) {
      final saved = await ProgressService.getProgress(widget.book.title);
      if (saved != null && saved >= 0 && saved < widget.book.pages.length) {
        currentPageIndex = saved;
        _pageController.jumpToPage(saved);
      }
    }
  }

  Future<void> _loadExistingNoteForCurrent() async {
    final note = await NotesService.getNote(widget.book.title, currentPageIndex);
    _existingNote = note;
    _noteController.text = note ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _playCurrentPageAudio() async {
    if (currentPageIndex < widget.book.pages.length) {
      String audioPath = widget.book.pages[currentPageIndex].audioPath;
      await AudioService.playAudio(audioPath);
      if (mounted) {
        setState(() {
          isAudioPlaying = true;
        });
      }
    }
  }

  Future<void> _onPageChanged(int index) async {
    setState(() {
      currentPageIndex = index;
    });
    await ProgressService.saveProgress(widget.book.title, currentPageIndex);
    await _loadExistingNoteForCurrent();
    await _playCurrentPageAudio();
  }

  Future<void> _toggleFavorite() async {
    bool currentState = favoriteStates[currentPageIndex] ?? false;

    if (currentState) {
      await FavoritesService.removeFromFavorites(widget.book.title, currentPageIndex);
    } else {
      await FavoritesService.addToFavorites(
        widget.book.title,
        currentPageIndex,
        widget.book.pages[currentPageIndex].imagePath,
      );
    }

    setState(() {
      favoriteStates[currentPageIndex] = !currentState;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentState ? 'Favorilerden kaldırıldı' : 'Favorilere eklendi',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _shareCurrentPage() {
    final page = widget.book.pages[currentPageIndex];
    String shareText = '${widget.book.title} - Sayfa ${currentPageIndex + 1}\n';
    shareText += 'Anahtar kelimeler: ${page.keywords.join(', ')}';
    Share.share(shareText);
  }

  void _showNoteDialog() {
    _noteController.text = _existingNote ?? '';
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Not Al'),
          content: TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              hintText: 'Notunuzu buraya yazın...',
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () async {
                await NotesService.saveNote(
                  widget.book.title,
                  currentPageIndex,
                  _noteController.text,
                );
                _existingNote = _noteController.text;
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Not kaydedildi')),
                  );
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _noteController.dispose();
    AudioService.stopAudio();
    super.dispose();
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
      appBar: AppBar(
        title: Text(
          widget.book.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFDFCFB),
              const Color(0xFFF1F0FF),
              const Color(0xFFE3E1FF),
            ],
          ),
        ),
        child: widget.book.pages.isEmpty
            ? const Center(
                child: Text(
                  'Bu kitapta sayfa bulunamadı',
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
                    itemCount: widget.book.pages.length,
                    onPageChanged: (index) {
                      _onPageChanged(index);
                    },
                    itemBuilder: (context, index) {
                      return _buildPageContent(widget.book.pages[index]);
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
                        '${currentPageIndex + 1}/${widget.book.pages.length}',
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
    const Color(0xFFFDFCFB),
    const Color(0xFFF1F0FF),
    const Color(0xFFE3E1FF),
    const Color(0xFFD6D3FF),
          ],
      stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 9,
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
          SafeArea(
            top: false,
            child: Container(
              height: 76,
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
}
