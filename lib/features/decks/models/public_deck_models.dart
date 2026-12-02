/// Models representing read-only public vocabulary decks & cards on Supabase.
class PublicDeckModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String band;
  final int orderIndex;
  final int cardCount;
  final int version;

  const PublicDeckModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.band,
    required this.orderIndex,
    required this.cardCount,
    required this.version,
  });

  factory PublicDeckModel.fromJson(Map<String, dynamic> json) {
    return PublicDeckModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'toeic_vocab').toString(),
      band: (json['band'] ?? '500+').toString(),
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      cardCount: (json['card_count'] as num?)?.toInt() ?? 0,
      version: (json['version'] as num?)?.toInt() ?? 1,
    );
  }

  /// Display title without hierarchical prefix (e.g. `Core 500+ - Phần 1`).
  String get shortTitle {
    final idx = title.lastIndexOf('::');
    if (idx < 0 || idx + 2 >= title.length) return title;
    return title.substring(idx + 2).trim();
  }
}

class PublicCardModel {
  final String id;
  final String deckId;
  final int orderIndex;
  final String front;
  final String back;
  final String? hint;
  final List<String> tags;

  const PublicCardModel({
    required this.id,
    required this.deckId,
    required this.orderIndex,
    required this.front,
    required this.back,
    this.hint,
    this.tags = const [],
  });

  factory PublicCardModel.fromJson(Map<String, dynamic> json) {
    final rawTags = (json['tags'] ?? '').toString();
    final parsedTags = rawTags
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    return PublicCardModel(
      id: (json['id'] ?? '').toString(),
      deckId: (json['deck_id'] ?? '').toString(),
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      front: (json['front'] ?? '').toString(),
      back: (json['back'] ?? '').toString(),
      hint: json['hint']?.toString(),
      tags: parsedTags,
    );
  }
}
