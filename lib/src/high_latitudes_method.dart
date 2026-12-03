/// Adjust Methods for Higher Latitudes, e.g. Scandinavian countries
enum HighLatitudesMethod {
  /// Middle of night, the default
  nightMiddle,

  /// Angle/60th of night
  angleBased,

  /// 1/7th of night
  oneSeventh,

  /// No adjustment
  none;

  static HighLatitudesMethod parse(String value) {
    return switch (value) {
      "nightMiddle" => HighLatitudesMethod.nightMiddle,
      "angleBased" => HighLatitudesMethod.angleBased,
      "oneSeventh" => HighLatitudesMethod.oneSeventh,
      "none" => HighLatitudesMethod.none,
      _ => throw UnsupportedError('Only nightMiddle, angleBased, oneSeventh and none'),
    };
  }
}
