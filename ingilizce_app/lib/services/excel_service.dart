import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:excel/excel.dart';
import '../models/book.dart';
import '../models/book_page.dart';

class ExcelService {
  static List<Book>? _cachedBooks;

  static Future<List<Book>> loadBooks() async {
    if (_cachedBooks != null) {
      return _cachedBooks!;
    }

    try {
      ByteData data = await rootBundle.load('assets/sistem.xlsx');
      var bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      var excel = Excel.decodeBytes(bytes);

      List<Book> books = [];

      for (var table in excel.tables.keys) {
        var sheet = excel.tables[table];
        if (sheet != null) {
          List<List<dynamic>> sheetData = [];
          
          for (var row in sheet.rows) {
            List<dynamic> rowData = [];
            for (var cell in row) {
              rowData.add(cell?.value);
            }
            sheetData.add(rowData);
          }

          if (sheetData.isNotEmpty) {
            Book book = Book.fromExcelSheet(table, sheetData);
            if (book.pages.isNotEmpty) {
              books.add(book);
            }
          }
        }
      }

      _cachedBooks = books;
      return books;
    } catch (e) {
      debugPrint('Excel dosyası okuma hatası: $e');
      return [];
    }
  }

  static List<Book> searchBooks(List<Book> books, String query) {
    if (query.isEmpty) return books;

    query = query.toLowerCase();
    List<Book> results = [];

    for (Book book in books) {
      Book? filteredBook = _filterBookByQuery(book, query);
      if (filteredBook != null) {
        results.add(filteredBook);
      }
    }

    return results;
  }

  static Book? _filterBookByQuery(Book book, String query) {
    List<BookPage> filteredPages = [];

    for (BookPage page in book.pages) {
      bool matchFound = false;
      
      // Anahtar kelimelerde ara
      for (String keyword in page.keywords) {
        if (keyword.toLowerCase().contains(query)) {
          matchFound = true;
          break;
        }
      }

      if (matchFound) {
        filteredPages.add(page);
      }
    }

    if (filteredPages.isNotEmpty) {
      return Book(
        title: book.title,
        coverImage: book.coverImage,
        pages: filteredPages,
      );
    }

    return null;
  }
}
