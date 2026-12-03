enum AsrMethod {
  /// Shafi`i, Maliki, Ja`fari, Handball
  standard(1.0),

  /// Hanafi
  hanafi(2.0);

  final double asrFactor;

  const AsrMethod(this.asrFactor);

  static AsrMethod parse(String name) {
    return switch (name) {
      "standard" => AsrMethod.standard,
      "hanafi" => AsrMethod.hanafi,
      _ => throw UnsupportedError("Only standard and hanafi"),
    };
  }
}
