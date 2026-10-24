class ComplaintModel {
  final String clientName;
  final String mobileNumber;
  final String vehicleNumber;
  final String complaintType;
  final String complaintDetails;
  final String city;
  final String priority;
  final String clientEmailAddress;

  const ComplaintModel({
    required this.clientName,
    required this.mobileNumber,
    required this.vehicleNumber,
    required this.complaintType,
    required this.complaintDetails,
    required this.city,
    required this.priority,
    required this.clientEmailAddress,
  });

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'mobileNumber': mobileNumber,
      'vehicleNumber': vehicleNumber,
      'complaintType': complaintType,
      'complaintDetails': complaintDetails,
      'city': city,
      'priority': priority,
      'clientEmailAddress': clientEmailAddress,
    };
  }

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      clientName: map['clientName'] as String? ?? '',
      mobileNumber: map['mobileNumber'] as String? ?? '',
      vehicleNumber: map['vehicleNumber'] as String? ?? '',
      complaintType: map['complaintType'] as String? ?? '',
      complaintDetails: map['complaintDetails'] as String? ?? '',
      city: map['city'] as String? ?? '',
      priority: map['priority'] as String? ?? 'Normal',
      clientEmailAddress: map['clientEmailAddress'] as String? ?? '',
    );
  }
}
