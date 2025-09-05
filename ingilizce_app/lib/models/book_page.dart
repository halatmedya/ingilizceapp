class BookPage {
  final String imagePath;
  final String audioPath;
  final String? videoPath;
  final List<String> keywords;

  BookPage({
    required this.imagePath,
    required this.audioPath,
    this.videoPath,
    required this.keywords,
  });

  factory BookPage.fromExcelRow(List<dynamic> row) {
    String imagePath = row[0]?.toString() ?? '';
    String audioPath = row[1]?.toString() ?? '';
    String? videoPath = row[2]?.toString();
    String keywordsString = row[3]?.toString() ?? '';
    
    List<String> keywords = keywordsString
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return BookPage(
      imagePath: 'assets/images/$imagePath',
      audioPath: 'assets/ses/$audioPath',
      videoPath: videoPath,
      keywords: keywords,
    );
  }
}
