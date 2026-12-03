import 'calculation_method.dart';

enum CalculationMethodType {
  /// Muslim World League
  mwl,

  /// Islamic Society of North America (ISNA)
  isna,

  /// Egyptian General Authority of Survey
  egypt,

  /// Umm Al-Qura University, Makkah
  makkah,

  /// University of Islamic Sciences, Karachi
  karachi,

  /// Institute of Geophysics, University of Tehran
  tehran,

  /// Shia Ithna-Ashari, Leva Institute, Qum
  qom;

  static CalculationMethodType parse(String value) {
    return switch (value) {
      "mwl" => CalculationMethodType.mwl,
      "isna" => CalculationMethodType.isna,
      "egypt" => CalculationMethodType.egypt,
      "makkah" => CalculationMethodType.makkah,
      "karachi" => CalculationMethodType.karachi,
      "tehran" => CalculationMethodType.tehran,
      "qom" => CalculationMethodType.qom,
      _ => throw UnsupportedError("Only tehran and qom"),
    };
  }

  CalculationMethod toCalculationMethod() {
    return switch (this) {
      CalculationMethodType.mwl => CalculationMethod.mwl(),
      CalculationMethodType.isna => CalculationMethod.isna(),
      CalculationMethodType.egypt => CalculationMethod.egypt(),
      CalculationMethodType.makkah => CalculationMethod.makkah(),
      CalculationMethodType.karachi => CalculationMethod.karachi(),
      CalculationMethodType.tehran => CalculationMethod.tehran(),
      CalculationMethodType.qom => CalculationMethod.jafari(),
    };
  }
}
