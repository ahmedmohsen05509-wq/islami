class ZikrItem {
  final String category;
  final String count;
  final String description;
  final String reference;
  final String content;

  ZikrItem({
    required this.category,
    required this.count,
    required this.description,
    required this.reference,
    required this.content,
  });

  static String _cleanText(String? str) {
    if (str == null || str.trim().isEmpty) return '';
    String cleaned = str.replaceAll('\\n', '\n');
    cleaned = cleaned.replaceAll(RegExp(r"^[\'\s,\n\\]+"), '');
    cleaned = cleaned.replaceAll(RegExp(r"[\'\s,\n\\]+$"), '');
    return cleaned.trim();
  }

  factory ZikrItem.fromJson(Map<String, dynamic> json) {
    final rawCount = _cleanText(json['count']?.toString());
    return ZikrItem(
      category: _cleanText(json['category'] as String?),
      count: rawCount.isEmpty ? '1' : rawCount,
      description: _cleanText(json['description'] as String?),
      reference: _cleanText(json['reference'] as String?),
      content: _cleanText(json['content'] as String?),
    );
  }
}
