/// Model representing the response from POST /api/update_user_profile.
class ProfileUpdateModel {
  final bool status;
  final String message;

  const ProfileUpdateModel({
    required this.status,
    required this.message,
  });

  factory ProfileUpdateModel.fromMap(Map<String, dynamic> map) {
    return ProfileUpdateModel(
      status: _parseBool(map['status']),
      message: (map['message'] ?? '').toString(),
    );
  }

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
    };
  }
}
