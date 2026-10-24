class Vehicle {
  final String type;
  final String image;
  final String licensePlate;
  final String address;

  Vehicle(this.type, this.image, this.licensePlate, this.address);

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'image': image,
      'licensePlate': licensePlate,
      'address': address,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      map['type'] ?? '',
      map['image'] ?? '',
      map['licensePlate'] ?? '',
      map['address'] ?? '',
    );
  }
}
