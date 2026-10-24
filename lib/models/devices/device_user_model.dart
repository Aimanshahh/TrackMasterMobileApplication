import 'package:track_master/models/devices/pivot_model.dart';

/// Represents a single entry in the `users` array of a GPSWOX device.
///
/// Each user object contains owner/contact info and the relationship [pivot].
class DeviceUserModel {
  final int? id;
  final String? name;
  final String? email;
  final String? phone;
  final PivotModel? pivot;

  const DeviceUserModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.pivot,
  });

  factory DeviceUserModel.fromMap(Map<String, dynamic> map) {
    return DeviceUserModel(
      id: _parseInt(map['id']),
      name: map['name']?.toString(),
      email: map['email']?.toString(),
      phone: map['phone']?.toString(),
      pivot: map['pivot'] is Map
          ? PivotModel.fromMap(
              (map['pivot'] as Map).cast<String, dynamic>(),
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'pivot': pivot?.toMap(),
    };
  }

  DeviceUserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    PivotModel? pivot,
  }) {
    return DeviceUserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      pivot: pivot ?? this.pivot,
    );
  }

  /// Returns `true` if the owner has a non-empty phone number.
  bool get hasPhone => phone != null && phone!.trim().isNotEmpty;

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
