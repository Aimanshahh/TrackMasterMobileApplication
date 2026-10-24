import 'package:flutter/material.dart';

class OverviewItem {
  final String image;
  final String label;
  final Color color;

  OverviewItem(this.image, this.label, this.color);

  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'label': label,
      'color': color.value,
    };
  }

  factory OverviewItem.fromMap(Map<String, dynamic> map) {
    return OverviewItem(
      map['image'] ?? '',
      map['label'] ?? '',
      Color(map['color'] as int? ?? 0xFF000000),
    );
  }
}
