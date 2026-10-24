class DeviceSummaryData {
  final String parkedDuration;
  final String idleDuration;
  final String driveDuration;
  final String maxSpeed;
  final String avgSpeed;
  final String fuelUsed;
  final String overspeed;
  final String trips;
  final String distance;
  final String stopCount;

  DeviceSummaryData({
    required this.parkedDuration,
    required this.idleDuration,
    required this.driveDuration,
    required this.maxSpeed,
    required this.avgSpeed,
    required this.fuelUsed,
    required this.overspeed,
    required this.trips,
    required this.distance,
    required this.stopCount,
  });

  factory DeviceSummaryData.empty() {
    return DeviceSummaryData(
      parkedDuration: '00:00:00',
      idleDuration: '00:00:00',
      driveDuration: '00:00:00',
      maxSpeed: '0 KPH',
      avgSpeed: '0 KPH',
      fuelUsed: '0.00 Liters',
      overspeed: '0 / 0',
      trips: '0',
      distance: '0.00 km',
      stopCount: '0',
    );
  }
}
