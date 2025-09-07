import 'package:flutter/material.dart';
import 'package:ingilizce_app/models/book.dart';
import 'package:ingilizce_app/models/book_page.dart';
import 'package:ingilizce_app/screens/test_listen_pick_image_screen.dart';
import 'package:ingilizce_app/screens/test_look_pick_sound_screen.dart';
import 'package:ingilizce_app/screens/test_listen_reveal_image_screen.dart';
import 'package:ingilizce_app/services/excel_service.dart';
import 'package:ingilizce_app/services/asset_preloader.dart';
import 'package:ingilizce_app/widgets/framed_scaffold.dart';

class SelfTestMenuScreen extends StatefulWidget {
  const SelfTestMenuScreen({super.key});

  @override
  State<SelfTestMenuScreen> createState() => _SelfTestMenuScreenState();
}

class _SelfTestMenuScreenState extends State<SelfTestMenuScreen> {
  bool _loading = true;
  List<String> _categories = const [];
  String _selected = 'Hepsi';
  bool _timed = false;
  int _perQuestionSeconds = 12;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final books = await ExcelService.loadBooks();
    final names = books.map((Book b) => b.title).toList();
    names.sort();
    setState(() {
      _categories = ['Hepsi', ...names];
      _selected = 'Hepsi';
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FramedScaffold(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Kendini Test Et'),
          backgroundColor: const Color(0xFFFF6584),
          centerTitle: true,
        ),
        backgroundColor: const Color(0xFFfde7b5),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF8B7355), width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE3E9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.psychology_alt, color: Color(0xFFFF6584), size: 28),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kendini Test Et',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                SizedBox(height: 4),
                                Text('Kategori seç, süreyi ayarla ve bir mod başlat.',
                                    style: TextStyle(color: Colors.black54)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Kategori seçimi
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        InputDecorator(
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B7355), width: 1),
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selected,
                              isExpanded: true,
                              items: _categories
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) => setState(() => _selected = v ?? 'Hepsi'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Süreli mod
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF8B7355), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.timer, color: Color(0xFFFF6584)),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text('Süreli mod',
                                    style: TextStyle(fontWeight: FontWeight.w600)),
                              ),
                              Switch(
                                value: _timed,
                                onChanged: (v) => setState(() => _timed = v),
                              ),
                            ],
                          ),
                          if (_timed) ...[
                            const SizedBox(height: 8),
                            const Text('Süre/Soru', style: TextStyle(fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [8, 10, 12, 15, 20].map((s) {
                                final selected = s == _perQuestionSeconds;
                                return ChoiceChip(
                                  label: Text('$s sn'),
                                  selected: selected,
                                  onSelected: (_) => setState(() => _perQuestionSeconds = s),
                                  selectedColor: const Color(0xFFFF6584),
                                  labelStyle: TextStyle(
                                    color: selected ? Colors.white : const Color(0xFF8B7355),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  backgroundColor: const Color(0xFFFFE3E9),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Actions
                    _buildMenuButton(
                      context,
                      title: '1) Sesi dinle, görseli seç',
                      subtitle: '20 soru • doğruya konfeti',
                      onTap: () async {
                        await _startTestWithLoading(
                          context: context,
                          testType: 'listen',
                          categoryTitle: _selected == 'Hepsi' ? null : _selected,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuButton(
                      context,
                      title: '2) Görsele bak, sesi bul',
                      subtitle: '20 soru • doğruya konfeti',
                      onTap: () async {
                        await _startTestWithLoading(
                          context: context,
                          testType: 'look',
                          categoryTitle: _selected == 'Hepsi' ? null : _selected,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuButton(
                      context,
                      title: '3) Sesi dinle, görseli aç',
                      subtitle: '20 soru • kartı çevir',
                      onTap: () async {
                        await _startTestWithLoading(
                          context: context,
                          testType: 'reveal',
                          categoryTitle: _selected == 'Hepsi' ? null : _selected,
                        );
                      },
                    ),
                  ],
                ),
              ),
      ));
  }

  Widget _buildMenuButton(BuildContext context,
      {required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF8B7355), width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.play_circle_fill, color: Color(0xFFFF6584), size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // Test'i loading ile başlat
  Future<void> _startTestWithLoading({
    required BuildContext context,
    required String testType,
    String? categoryTitle,
  }) async {
    try {
      // Test için gerekli sayfaları topla
      List<Book> allBooks = await ExcelService.loadBooks();
      List<BookPage> testPages = [];
      
      if (categoryTitle == null) {
        // Tüm kitaplardan sayfaları al
        for (Book book in allBooks) {
          testPages.addAll(book.pages);
        }
      } else {
        // Sadece seçili kategoriden sayfaları al
        Book? selectedBook = allBooks.firstWhere(
          (book) => book.title == categoryTitle,
          orElse: () => allBooks.first,
        );
        testPages.addAll(selectedBook.pages);
      }
      
      // Loading sayfasına navigate et
      bool? result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) {
            return PreloadingDialog(
              title: 'Test Hazırlanıyor...',
              isExplore: false,
              isTest: true,
              preloadFunction: (onProgress) async {
                await AssetPreloader.preloadTestAssets(
                  context: context,
                  testPages: testPages.take(20).toList(), // İlk 20 soruyu preload et
                  onProgress: onProgress,
                );
              },
            );
          },
        ),
      );

      // Preloading tamamlandıysa test'i başlat
      if (result == true && mounted) {
        if (testType == 'listen') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TestListenPickImageScreen(
                timed: _timed,
                perQuestionSeconds: _perQuestionSeconds,
                categoryTitle: categoryTitle,
              ),
            ),
          );
        } else if (testType == 'look') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TestLookPickSoundScreen(
                timed: _timed,
                perQuestionSeconds: _perQuestionSeconds,
                categoryTitle: categoryTitle,
              ),
            ),
          );
        } else if (testType == 'reveal') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TestListenRevealImageScreen(
                timed: _timed,
                perQuestionSeconds: _perQuestionSeconds,
                categoryTitle: categoryTitle,
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Test başlatma hatası: $e');
      // Hata durumunda da test'i başlat
      if (mounted) {
        _navigateToTest(testType, categoryTitle);
      }
    }
  }

  void _navigateToTest(String testType, String? categoryTitle) {
    if (testType == 'listen') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TestListenPickImageScreen(
            timed: _timed,
            perQuestionSeconds: _perQuestionSeconds,
            categoryTitle: categoryTitle,
          ),
        ),
      );
    } else if (testType == 'look') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TestLookPickSoundScreen(
            timed: _timed,
            perQuestionSeconds: _perQuestionSeconds,
            categoryTitle: categoryTitle,
          ),
        ),
      );
    } else if (testType == 'reveal') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TestListenRevealImageScreen(
            timed: _timed,
            perQuestionSeconds: _perQuestionSeconds,
            categoryTitle: categoryTitle,
          ),
        ),
      );
    }
  }
}
