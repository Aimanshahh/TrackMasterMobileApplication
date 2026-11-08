class GenerateReportResponseModel {
  final int status;
  final String url;

  const GenerateReportResponseModel({
    required this.status,
    required this.url,
  });

  factory GenerateReportResponseModel.fromMap(Map<String, dynamic> map) {
    final dynamic rawStatus = map['status'];
    final int status = rawStatus is num
        ? rawStatus.toInt()
        : int.tryParse(rawStatus?.toString() ?? '') ?? 0;

    return GenerateReportResponseModel(
      status: status,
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
