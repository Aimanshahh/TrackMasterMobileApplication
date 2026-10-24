/// Represents the `traccar` object in the GPSWOX get_devices response.
class TraccarModel {
  final int? id;
  final int? deviceId;
  final int? traccarId;
  final int? port;
  final String? protocol;
  final Map<String, dynamic>? attributes;
  final dynamic other;

  const TraccarModel({
    this.id,
    this.deviceId,
    this.traccarId,
    this.port,
    this.protocol,
    this.attributes,
    this.other,
  });

  factory TraccarModel.fromMap(Map<String, dynamic> map) {
    return TraccarModel(
      id: _parseInt(map['id']),
      deviceId: _parseInt(map['device_id']),
      traccarId: _parseInt(map['traccar_id']),
      port: _parseInt(map['port']),
      protocol: map['protocol']?.toString(),
      attributes: map['attributes'] is Map
          ? Map<String, dynamic>.from(map['attributes'] as Map)
          : null,
      other: map['other'],
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'device_id': deviceId,
      'traccar_id': traccarId,
      'port': port,
      'protocol': protocol,
      'attributes': attributes,
      'other': other,
    };
  }

  TraccarModel copyWith({
    int? id,
    int? deviceId,
    int? traccarId,
    int? port,
    String? protocol,
    Map<String, dynamic>? attributes,
    dynamic other,
  }) {
    return TraccarModel(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      traccarId: traccarId ?? this.traccarId,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      attributes: attributes ?? this.attributes,
      other: other ?? this.other,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
