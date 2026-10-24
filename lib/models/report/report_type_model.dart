class ReportTypeModel {
  final int id;
  final String title;

  const ReportTypeModel({
    required this.id,
    required this.title,
  });

  factory ReportTypeModel.fromMap(Map<String, dynamic> map) {
    return ReportTypeModel(
      id: map['id'] as int? ?? 0,
      title: (map['title'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
    };
  }
}
