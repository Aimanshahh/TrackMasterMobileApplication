class BuyTrackerModel {
  final String clientName;
  final String mobileNumber;
  final String city;
  final String vehicleType;
  final String numberOfVehicles;
  final String needInstallation;
  final String clientEmailAddress;
  final String instructionIfAny;

  const BuyTrackerModel({
    required this.clientName,
    required this.mobileNumber,
    required this.city,
    required this.vehicleType,
    required this.numberOfVehicles,
    required this.needInstallation,
    required this.clientEmailAddress,
    required this.instructionIfAny,
  });

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'mobileNumber': mobileNumber,
      'city': city,
      'vehicleType': vehicleType,
      'numberOfVehicles': numberOfVehicles,
      'needInstallation': needInstallation,
      'clientEmailAddress': clientEmailAddress,
      'instructionIfAny': instructionIfAny,
    };
  }

  factory BuyTrackerModel.fromMap(Map<String, dynamic> map) {
    return BuyTrackerModel(
      clientName: map['clientName'] as String? ?? '',
      mobileNumber: map['mobileNumber'] as String? ?? '',
      city: map['city'] as String? ?? '',
      vehicleType: map['vehicleType'] as String? ?? 'Commercial',
      numberOfVehicles: map['numberOfVehicles'] as String? ?? '',
      needInstallation: map['needInstallation'] as String? ?? 'Yes',
      clientEmailAddress: map['clientEmailAddress'] as String? ?? '',
      instructionIfAny: map['instructionIfAny'] as String? ?? '',
    );
  }
}
