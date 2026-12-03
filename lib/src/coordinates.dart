class Coordinates {
  /// Observer latitude, [0-90)
  final double latitude;

  /// Observer longitude, [0-180)
  final double longitude;

  /// Observer height/elevation/altitude in meters, 0 is global seas level
  final double elevation;

  Coordinates(
    this.latitude,
    this.longitude,
    this.elevation,
  );
}
