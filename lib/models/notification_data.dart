import 'package:flutter/material.dart';

class NotificationData {
  final String title;
  final String description;
  final String location;
  final String gps;
  final IconData icon;

  NotificationData(this.title, this.description, this.location, this.gps, this.icon);

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'gps': gps,
      'icon': icon.codePoint,
    };
  }

  factory NotificationData.fromMap(Map<String, dynamic> map) {
    return NotificationData(
      map['title'] ?? '',
      map['description'] ?? '',
      map['location'] ?? '',
      map['gps'] ?? '',
      IconData(map['icon'] as int? ?? 0xe000, fontFamily: 'MaterialIcons'),
    );
  }
}
