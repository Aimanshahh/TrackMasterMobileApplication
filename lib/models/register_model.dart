/// Model representing the response returned by POST /api/register.
///
/// Uses safe type coercion in [fromMap] so it never throws a [TypeError]
/// regardless of whether the server returns status as bool, int, or string.
class RegisterModel {
  final bool status;
  final String message;
  final RegisterData? data;

  const RegisterModel({
    required this.status,
    required this.message,
    this.data,
  });

  factory RegisterModel.fromMap(Map<String, dynamic> map) {
    return RegisterModel(
      // Safely parse status: handles true/false (bool), 1/0 (int), "true"/"1" (String)
      status: _parseBool(map['status']),
      message: (map['message'] ?? '').toString(),
      data: map['data'] is Map
          ? RegisterData.fromMap((map['data'] as Map).cast<String, dynamic>())
          : null,
    );
  }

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
    };
  }

  @override
  String toString() =>
      'RegisterModel(status: $status, message: $message, data: $data)';
}

class RegisterData {
  final String token;
  final RegisterUser? user;

  const RegisterData({
    required this.token,
    this.user,
  });

  factory RegisterData.fromMap(Map<String, dynamic> map) {
    return RegisterData(
      token: (map['token'] ?? '').toString(),
      user: map['user'] is Map
          ? RegisterUser.fromMap(
              (map['user'] as Map).cast<String, dynamic>())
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

class RegisterUser {
  final int? id;
  final String username;
  final String email;

  const RegisterUser({
    this.id,
    required this.username,
    required this.email,
  });

  factory RegisterUser.fromMap(Map<String, dynamic> map) {
    return RegisterUser(
      id: map['id'] is int ? map['id'] as int : null,
      username: (map['username'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'username': username,
      'email': email,
    };
  }

  @override
  String toString() =>
      'RegisterUser(id: $id, username: $username, email: $email)';
}
