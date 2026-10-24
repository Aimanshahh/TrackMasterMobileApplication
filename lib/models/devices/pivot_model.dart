/// Represents the `pivot` object that appears in user–device and service–device
/// relationship tables in the GPSWOX API response.
class PivotModel {
  final int? deviceId;
  final int? userId;

  const PivotModel({
    this.deviceId,
    this.userId,
  });

  factory PivotModel.fromMap(Map<String, dynamic> map) {
    return PivotModel(
      deviceId: _parseInt(map['device_id']),
      userId: _parseInt(map['user_id']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'device_id': deviceId,
      'user_id': userId,
    };
  }

  PivotModel copyWith({
    int? deviceId,
    int? userId,
  }) {
    return PivotModel(
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
