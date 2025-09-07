import 'book_page.dart';

class Book {
  final String title;
  final String coverImage;
  final List<BookPage> pages;

  Book({
    required this.title,
    required this.coverImage,
    required this.pages,
  });

  factory Book.fromExcelSheet(String title, List<List<dynamic>> sheetData) {
    List<BookPage> pages = [];
    
    // İlk satır header olduğu için atlıyoruz
    for (int i = 1; i < sheetData.length; i++) {
      if (sheetData[i].isNotEmpty) {
        pages.add(BookPage.fromExcelRow(sheetData[i]));
      }
    }

    // Kapak resmi için assets/kapaklar/ klasöründen al
    String coverImage = _getCoverImagePath(title);

    return Book(
      title: title,
      coverImage: coverImage,
      pages: pages,
    );
  }

  static String _getCoverImagePath(String title) {
    // Kitap başlığına göre kapak resmi yolunu belirle
    String lowerTitle = title.toLowerCase();
    
    if (lowerTitle.contains('hayvan')) {
      return 'assets/kapaklar/Hayvanlar.png';
    } else if (lowerTitle.contains('giysi')) {
      return 'assets/kapaklar/Giysiler.png';
    } else if (lowerTitle.contains('renk') && (lowerTitle.contains('şekil') || lowerTitle.contains('sekil'))) {
      return 'assets/kapaklar/Renkler_ve_Sekiller.png';
    } else if (lowerTitle.contains('vücut') || lowerTitle.contains('vucut') || lowerTitle.contains('bölüm') || lowerTitle.contains('bolum')) {
      return 'assets/kapaklar/Vucut_Bolumleri.png';
    } else if (lowerTitle.contains('yiyecek') || lowerTitle.contains('içecek') || lowerTitle.contains('icecek')) {
      return 'assets/kapaklar/Yiyecek_Icecek.png';
    } else if (lowerTitle.contains('türkçe') || lowerTitle.contains('turkce')) {
      return 'assets/kapaklar/Turkce_Ingilizce_Fiiller.png';
    } else if (lowerTitle.contains('insan') || lowerTitle.contains('i̇nsan')) {
      return 'assets/kapaklar/Insanlar.png';
    } else if (lowerTitle.contains('ev')) {
      return 'assets/kapaklar/Ev.png';
    } else if (lowerTitle.contains('zıt') || lowerTitle.contains('zit') || lowerTitle.contains('anlamlı') || lowerTitle.contains('anlamli')) {
      return 'assets/kapaklar/Zit_Anlamlilar.png';
    } else {
      // Debug için title'ı yazdıralım
      print('Kapak bulunamadı: "$title"');
      return '';
    }
  }
}
