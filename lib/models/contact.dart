class Contact {
  final String name;
  final String number;
  final bool isFavorite;

  /// When the contact was added (milliseconds since 1970).
  /// 0 means "added before we started tracking dates".
  final int addedAt;

  const Contact({
    required this.name,
    required this.number,
    this.isFavorite = false,
    this.addedAt = 0,
  });

  /// Returns a copy with some fields changed.
  Contact copyWith({
    String? name,
    String? number,
    bool? isFavorite,
    int? addedAt,
  }) {
    return Contact(
      name: name ?? this.name,
      number: number ?? this.number,
      isFavorite: isFavorite ?? this.isFavorite,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Removes spaces, dashes and brackets so "0300 123-4567" and
  /// "03001234567" are treated as the same number.
  static String normalize(String raw) =>
      raw.replaceAll(RegExp(r'[\s\-()]'), '');

  Map<String, dynamic> toJson() => {
        'name': name,
        'number': number,
        'favorite': isFavorite,
        'addedAt': addedAt,
      };

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        name: json['name'] as String,
        number: json['number'] as String,
        isFavorite: json['favorite'] as bool? ?? false,
        addedAt: json['addedAt'] as int? ?? 0,
      );
}