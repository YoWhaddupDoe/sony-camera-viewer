class Photo {
  final String id;
  final String title;
  final String contentType;
  final String downloadUrl;
  final String? thumbnailUrl;
  final String? dateTime;
  final int? size;

  const Photo({
    required this.id,
    required this.title,
    required this.contentType,
    required this.downloadUrl,
    this.thumbnailUrl,
    this.dateTime,
    this.size,
  });

  bool get isRaw => contentType.contains('arw') || contentType.contains('raw');
  bool get isJpeg => contentType.contains('jpeg') || contentType.contains('jpg');

  String get fileExtension {
    if (isRaw) return '.arw';
    if (isJpeg) return '.jpg';
    return '.bin';
  }

  String get displayName => title.isNotEmpty ? title : id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Photo &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Photo(id: $id, title: $title, type: $contentType)';
}
