class GenerateReportResponseModel {
  final int status;
  final String url;

  const GenerateReportResponseModel({
    required this.status,
    required this.url,
  });

  factory GenerateReportResponseModel.fromMap(Map<String, dynamic> map) {
    return GenerateReportResponseModel(
      status: map['status'] as int? ?? 0,
      url: (map['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'url': url,
    };
  }
}
