class UserModel {
  final int userId;
  final String email;
  final String expirationDate;
  final int daysLeft;
  final String plan;
  final int devicesLimit;
  final int groupId;
  final UserDataModel data;

  UserModel({
    required this.userId,
    required this.email,
    required this.expirationDate,
    required this.daysLeft,
    required this.plan,
    required this.devicesLimit,
    required this.groupId,
    required this.data,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? 0,
      email: json['email'] ?? '',
      expirationDate: json['expiration_date'] ?? '',
      daysLeft: json['days_left'] ?? 0,
      plan: json['plan'] ?? '',
      devicesLimit: json['devices_limit'] ?? 0,
      groupId: json['group_id'] ?? 0,
      data: UserDataModel.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'expiration_date': expirationDate,
      'days_left': daysLeft,
      'plan': plan,
      'devices_limit': devicesLimit,
      'group_id': groupId,
      'data': data.toJson(),
    };
  }
}

class UserDataModel {
  final int id;
  final int active;
  final int groupId;
  final int devicesLimit;
  final String customerName;
  final String username;
  final String email;
  final String phoneNumber;
  final String subscriptionExpiration;

  UserDataModel({
    required this.id,
    required this.active,
    required this.groupId,
    required this.devicesLimit,
    required this.customerName,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.subscriptionExpiration,
  });

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel(
      id: json['id'] ?? 0,
      active: json['active'] ?? 0,
      groupId: json['group_id'] ?? 0,
      devicesLimit: json['devices_limit'] ?? 0,
      customerName: json['customer_name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      subscriptionExpiration: json['subscription_expiration'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'active': active,
      'group_id': groupId,
      'devices_limit': devicesLimit,
      'customer_name': customerName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'subscription_expiration': subscriptionExpiration,
    };
  }
}
