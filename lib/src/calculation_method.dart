import 'calculation_method_type.dart';
import 'midnight_method.dart';
import 'minute_or_angle_double.dart';

class CalculationMethod {
  late final MinuteOrAngleDouble fajr;
  late final MinuteOrAngleDouble isha;
  late final MinuteOrAngleDouble maghrib;
  late final MidnightMethod defaultMidnight;

  /// Muslim World League
  CalculationMethod.mwl() {
    fajr = 18.deg();
    isha = 17.deg();
    maghrib = 0.min();
    defaultMidnight = MidnightMethod.midSunsetToSunrise();
  }

  /// Islamic Society of North America (ISNA)
  CalculationMethod.isna() {
    fajr = 15.deg();
    isha = 15.deg();
    maghrib = 0.min();
    defaultMidnight = MidnightMethod.midSunsetToSunrise();
  }

  /// Egyptian General Authority of Survey
  CalculationMethod.egypt() {
    fajr = 19.5.deg();
    isha = 17.5.deg();
    maghrib = 0.min();
    defaultMidnight = MidnightMethod.midSunsetToSunrise();
  }

  /// Umm Al-Qura University, Makkah
  CalculationMethod.makkah() {
    fajr = 18.5.deg();
    isha = 90.deg();
    maghrib = 0.min();
    defaultMidnight = MidnightMethod.midSunsetToSunrise();
  }

  /// University of Islamic Sciences, Karachi
  CalculationMethod.karachi() {
    fajr = 18.deg();
    isha = 18.deg();
    maghrib = 0.min();
    defaultMidnight = MidnightMethod.midSunsetToSunrise();
  }

  /// Institute of Geophysics, University of Tehran
  CalculationMethod.tehran() {
    fajr = 17.7.deg();
    isha = 14.deg();
    maghrib = 4.5.deg();
    defaultMidnight = MidnightMethod.midSunsetToFajr();
  }

  /// Shia Ithna-Ashari, Leva Institute, Qum
  CalculationMethod.jafari() {
    fajr = 16.deg();
    isha = 14.deg();
    maghrib = 4.deg();
    defaultMidnight = MidnightMethod.midSunsetToFajr();
  }

  bool isJafari() => defaultMidnight == MidnightMethod.midSunsetToFajr();

  static CalculationMethod find(CalculationMethodType type) {
    return switch (type) {
      CalculationMethodType.mwl => CalculationMethod.mwl(),
      CalculationMethodType.isna => CalculationMethod.isna(),
      CalculationMethodType.tehran => CalculationMethod.tehran(),
      CalculationMethodType.egypt => CalculationMethod.egypt(),
      CalculationMethodType.qom => CalculationMethod.jafari(),
      CalculationMethodType.karachi => CalculationMethod.karachi(),
      CalculationMethodType.makkah => CalculationMethod.makkah(),
    };
  }
}
