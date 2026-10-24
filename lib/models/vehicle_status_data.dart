import 'package:flutter/material.dart';

class VehicleStatusData {
  final int number;
  final String label;
  final Color color;

  VehicleStatusData(this.number, this.label, this.color);

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'label': label,
      'color': color.value,
    };
  }

  factory VehicleStatusData.fromMap(Map<String, dynamic> map) {
    return VehicleStatusData(
      map['number'] as int? ?? 0,
      map['label'] ?? '',
      Color(map['color'] as int? ?? 0xFF000000),
    );
  }
}
