class SummaryItem {
  final String icon;
  final double value;
  final String description;
  final bool isToday;

  SummaryItem({
    this.isToday = false,
    required this.icon,
    required this.value,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'icon': icon,
      'value': value,
      'description': description,
      'isToday': isToday,
    };
  }

  factory SummaryItem.fromMap(Map<String, dynamic> map) {
    return SummaryItem(
      icon: map['icon'] ?? '',
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      isToday: map['isToday'] ?? false,
    );
  }
}
