/// Model class representing the response from the fuel prices API.
class FuelPriceModel {
  final int status;
  final double petrol;
  final double diesel;
  final double lpg;
  final double cng;
  final String? source;
  final String? updatedAt;

  const FuelPriceModel({
    required this.status,
    required this.petrol,
    required this.diesel,
    required this.lpg,
    required this.cng,
    this.source,
    this.updatedAt,
  });

  /// Factory method to parse from dynamic JSON Map.
  factory FuelPriceModel.fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return FuelPriceModel(
      status: map['status'] is int
          ? map['status'] as int
          : (int.tryParse(map['status']?.toString() ?? '') ?? 0),
      petrol: parseDouble(map['petrol']),
      diesel: parseDouble(map['diesel']),
      lpg: parseDouble(map['lpg']),
      cng: parseDouble(map['cng']),
      source: map['source']?.toString(),
      updatedAt: map['updated_at']?.toString(),
    );
  }

  /// Convert the model instance back into a JSON Map.
  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'petrol': petrol,
      'diesel': diesel,
      'lpg': lpg,
      'cng': cng,
      'source': source,
      'updated_at': updatedAt,
    };
  }
}
