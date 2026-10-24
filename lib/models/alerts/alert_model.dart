/// Model representing a GPSWOX alert configuration.
class AlertModel {
  final int? id;
  final String name;
  final bool active;
  final String type;
  final List<int> deviceIds;
  final List<int> geofenceIds;
  final bool soundNotification;
  final bool autoHidePopup;
  final bool pushNotification;
  final bool emailNotification;
  final bool webhookNotification;
  final bool roboCallNotification;
  final String email;
  final String webhookUrl;
  final String? roboCallType;
  final String? createdAt;

  const AlertModel({
    this.id,
    required this.name,
    this.active = true,
    required this.type,
    this.deviceIds = const [],
    this.geofenceIds = const [],
    this.soundNotification = false,
    this.autoHidePopup = false,
    this.pushNotification = false,
    this.emailNotification = false,
    this.webhookNotification = false,
    this.roboCallNotification = false,
    this.email = '',
    this.webhookUrl = '',
    this.roboCallType,
    this.createdAt,
  });

  /// Factory method to parse an alert from a JSON map safely.
  factory AlertModel.fromMap(Map<String, dynamic> map) {
    // Helper to parse lists of dynamic items to list of integers (IDs)
    List<int> parseIds(dynamic rawList) {
      if (rawList is List) {
        return rawList.map((item) {
          if (item is Map) {
            return _parseInt(item['id']) ?? 0;
          }
          return _parseInt(item) ?? 0;
        }).where((id) => id > 0).toList();
      }
      return const [];
    }

    // Safely parse notification configurations (often nested under 'notifications' or in root)
    final dynamic notif = map['notifications'] ?? map;
    
    // Auto hide popup, sound, push, email, webhook, robo call
    bool parseNotifBool(String key) {
      final val = notif is Map ? notif[key] : null;
      if (val == null) return false;
      return val == true || val == 1 || val == '1' || val.toString().toLowerCase() == 'true';
    }

    return AlertModel(
      id: _parseInt(map['id']),
      name: (map['name'] ?? '').toString(),
      active: _parseBool(map['active']),
      type: (map['type'] ?? 'custom').toString(),
      deviceIds: parseIds(map['devices']),
      geofenceIds: parseIds(map['geofences']),
      soundNotification: parseNotifBool('sound') || parseNotifBool('sound_notification'),
      autoHidePopup: parseNotifBool('auto_hide') || parseNotifBool('auto_hide_popup'),
      pushNotification: parseNotifBool('push') || parseNotifBool('push_notification'),
      emailNotification: parseNotifBool('email') || parseNotifBool('email_notification'),
      webhookNotification: parseNotifBool('webhook') || parseNotifBool('webhook_notification'),
      roboCallNotification: parseNotifBool('robo_call') || parseNotifBool('robo_call_notification'),
      email: (map['email'] ?? '').toString(),
      webhookUrl: (map['webhook_url'] ?? '').toString(),
      roboCallType: map['robo_call_type']?.toString(),
      createdAt: map['created_at']?.toString(),
    );
  }

  /// Converts the model into a request payload map for saving/updating on GPSWOX.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      if (id != null) 'alert_id': id,
      'name': name,
      'active': active ? 1 : 0,
      'type': type,
      'devices': deviceIds,
      'geofences': geofenceIds,
      'email': email,
      'sound_notification': soundNotification ? 1 : 0,
      'auto_hide_popup': autoHidePopup ? 1 : 0,
      'push_notification': pushNotification ? 1 : 0,
      'email_notification': emailNotification ? 1 : 0,
      'webhook_notification': webhookNotification ? 1 : 0,
      'webhook_url': webhookUrl,
      'robo_call_notification': roboCallNotification ? 1 : 0,
      if (roboCallType != null) 'robo_call_type': roboCallType,
      if (type == 'overspeed') 'overspeed': 80,
    };
  }

  /// Helper parser functions
  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }
}
