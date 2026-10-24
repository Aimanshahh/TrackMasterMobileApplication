class GeneratedReportModel {
  final int id;
  final String title;
  final int type;
  final String format;
  final String? url;
  final String? createdAt;

  const GeneratedReportModel({
    required this.id,
    required this.title,
    required this.type,
    required this.format,
    this.url,
    this.createdAt,
  });

  factory GeneratedReportModel.fromMap(Map<String, dynamic> map) {
    return GeneratedReportModel(
      id: map['id'] as int? ?? 0,
      title: (map['title'] ?? '').toString(),
      type: map['type'] as int? ?? 0,
      format: (map['format'] ?? '').toString(),
      url: map['url']?.toString(),
      createdAt: map['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'format': format,
      'url': url,
      'created_at': createdAt,
    };
  }
}
