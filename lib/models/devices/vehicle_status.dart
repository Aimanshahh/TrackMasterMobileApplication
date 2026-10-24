/// Computed status of a device based on real-time API data.
enum VehicleStatus {
  /// `speed > 0` — device is actively moving.
  running,

  /// Engine ON + `speed == 0` — device is stationary with engine running.
  idle,

  /// Engine OFF + device online + `speed == 0`.
  stopped,

  /// Device offline, expired, or has an invalid/missing timestamp.
  noData,
}
