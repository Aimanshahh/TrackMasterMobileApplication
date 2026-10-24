/// Represents the `tail` object — the GPS breadcrumb trail for a device.
class TailModel {
  final double? lat;
  final double? lng;

  const TailModel({this.lat, this.lng});

  factory TailModel.fromMap(Map<String, dynamic> map) {
    return TailModel(
      lat: _parseDouble(map['lat']),
      lng: _parseDouble(map['lng']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'lat': lat, 'lng': lng};
  }

  TailModel copyWith({double? lat, double? lng}) {
    return TailModel(lat: lat ?? this.lat, lng: lng ?? this.lng);
  }

  static double? _parseDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
