/// Represents the `current_driver` object in the GPSWOX get_devices response.
class DeviceDriverModel {
  final int? id;
  final int? userId;
  final String? name;
  final String? phone;
  final String? email;
  final String? address;
  final String? licenseNumber;
  final String? licenseExpiry;
  final String? createdAt;
  final String? updatedAt;

  const DeviceDriverModel({
    this.id,
    this.userId,
    this.name,
    this.phone,
    this.email,
    this.address,
    this.licenseNumber,
    this.licenseExpiry,
    this.createdAt,
    this.updatedAt,
  });

  factory DeviceDriverModel.fromMap(Map<String, dynamic> map) {
    return DeviceDriverModel(
      id: _parseInt(map['id']),
      userId: _parseInt(map['user_id']),
      name: map['name']?.toString(),
      phone: map['phone']?.toString(),
      email: map['email']?.toString(),
      address: map['address']?.toString(),
      licenseNumber: map['license_number']?.toString(),
      licenseExpiry: map['license_expiry']?.toString(),
      createdAt: map['created_at']?.toString(),
      updatedAt: map['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'license_number': licenseNumber,
      'license_expiry': licenseExpiry,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  DeviceDriverModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? licenseNumber,
    String? licenseExpiry,
    String? createdAt,
    String? updatedAt,
  }) {
    return DeviceDriverModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }
}
