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

    // Kapak resmi için ilk sayfanın resmini kullanıyoruz
    String coverImage = pages.isNotEmpty ? pages[0].imagePath : '';

    return Book(
      title: title,
      coverImage: coverImage,
      pages: pages,
    );
  }
}
