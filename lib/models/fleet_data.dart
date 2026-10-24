import 'package:flutter/material.dart';

class FleetData {
  final String fleetType;
  final double percentage;
  final Color color;
  final String label;

  FleetData(this.fleetType, this.percentage, this.color, this.label);

  Map<String, dynamic> toMap() {
    return {
      'fleetType': fleetType,
      'percentage': percentage,
      'color': color.value,
      'label': label,
    };
  }

  factory FleetData.fromMap(Map<String, dynamic> map) {
    return FleetData(
      map['fleetType'] ?? '',
      (map['percentage'] as num?)?.toDouble() ?? 0.0,
      Color(map['color'] as int? ?? 0xFF000000),
      map['label'] ?? '',
    );
  }
}
