/// Model representing the response returned by POST /api/login.
///
/// Uses safe type coercion in [fromMap] so it never throws a [TypeError]
/// regardless of whether the server returns status as bool, int, or string.
class LoginModel {
  final bool status;
  final String message;
  final LoginData? data;

  /// Top-level `user_api_hash` returned directly by GPSWOX login API.
  final String? userApiHash;

  const LoginModel({
    required this.status,
    required this.message,
    this.data,
    this.userApiHash,
  });

  factory LoginModel.fromMap(Map<String, dynamic> map) {
    return LoginModel(
      status: _parseBool(map['status']),
      message: (map['message'] ?? '').toString(),
      data: map['data'] is Map
          ? LoginData.fromMap((map['data'] as Map).cast<String, dynamic>())
          : null,
      // GPSWOX may return the hash at root level or inside data
      userApiHash: map['user_api_hash']?.toString(),
    );
  }

  /// Returns the effective API hash — checks root `user_api_hash` first,
  /// then falls back to `data.token` (same value on some GPSWOX builds).
  String? get effectiveApiHash =>
      (userApiHash?.isNotEmpty == true) ? userApiHash : data?.token;

  /// Converts any truthy server value to bool without throwing TypeError.
  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'status': status,
      'message': message,
      'data': data?.toMap(),
      'user_api_hash': userApiHash,
    };
  }

  @override
  String toString() =>
      'LoginModel(status: $status, message: $message, data: $data)';
}

class LoginData {
  final String token;
  final LoginUser? user;

  const LoginData({
    required this.token,
    this.user,
  });

  factory LoginData.fromMap(Map<String, dynamic> map) {
    return LoginData(
      token: (map['token'] ?? '').toString(),
      user: map['user'] is Map
          ? LoginUser.fromMap((map['user'] as Map).cast<String, dynamic>())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'token': token,
      'user': user?.toMap(),
    };
  }
}

class LoginUser {
  final int? id;
  final String name;
  final String email;

  const LoginUser({
    this.id,
    required this.name,
    required this.email,
  });

  factory LoginUser.fromMap(Map<String, dynamic> map) {
    return LoginUser(
      id: map['id'] is int ? map['id'] as int : null,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
    };
  }

  @override
  String toString() => 'LoginUser(id: $id, name: $name, email: $email)';
}
