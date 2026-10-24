/// Represents the `icon` object in the GPSWOX get_devices response.
class DeviceIconModel {
  final int? id;
  final String? path;
  final int? width;
  final int? height;
  final String? type;

  /// Raw icon_colors value — may be a Map or null depending on API version.
  final Map<String, dynamic>? iconColors;

  const DeviceIconModel({
    this.id,
    this.path,
    this.width,
    this.height,
    this.type,
    this.iconColors,
  });

  factory DeviceIconModel.fromMap(Map<String, dynamic> map) {
    return DeviceIconModel(
      id: _parseInt(map['id']),
      path: map['path']?.toString(),
      width: _parseInt(map['width']),
      height: _parseInt(map['height']),
      type: map['type']?.toString(),
      iconColors: map['icon_colors'] is Map
          ? (map['icon_colors'] as Map).cast<String, dynamic>()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'path': path,
      'width': width,
      'height': height,
      'type': type,
      'icon_colors': iconColors,
    };
  }

  DeviceIconModel copyWith({
    int? id,
    String? path,
    int? width,
    int? height,
    String? type,
    Map<String, dynamic>? iconColors,
  }) {
    return DeviceIconModel(
      id: id ?? this.id,
      path: path ?? this.path,
      width: width ?? this.width,
      height: height ?? this.height,
      type: type ?? this.type,
      iconColors: iconColors ?? this.iconColors,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
