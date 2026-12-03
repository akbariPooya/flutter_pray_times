import 'dart:math' as math;

import 'asr_method.dart';
import 'calculation_method.dart';
import 'coordinates.dart';
import 'high_latitudes_method.dart';
import 'midnight_method.dart';
import 'minute_or_angle_double.dart';

class PrayTimeModel {
  final double portionDay;
  late final String formatted;
  late final DateTime dateTime;

  PrayTimeModel(DateTime dateTime, this.portionDay) {
    this.dateTime = _toDateTime(dateTime, portionDay);
    formatted = _format(portionDay);
  }

  String _format(double portion) {
    int hours = portion.toInt();
    int minutes = ((portion - hours) * 60).toInt();
    if (minutes == 60) {
      hours += 1;
      minutes = 0;
    }
    return "${hours.toString()}:${minutes.toString().padLeft(2, '0')}";
  }

  DateTime _toDateTime(DateTime dateTime, double portion) {
    portion.toInt();
    int hours = portion.toInt();
    int minutes = ((portion - hours) * 60).toInt();
    if (minutes == 60) {
      hours += 1;
      minutes = 0;
    }
    return dateTime.add(Duration(
      hours: hours,
      minutes: minutes,
    ));
  }
}

class PrayTimes {
  static const double defaultImask = 5.0 / 24;
  static const double defaultFajr = 5.0 / 24;
  static const double defaultSunrise = 6.0 / 24;
  static const double defaultDhuhr = 12.0 / 24;
  static const double defaultAsr = 13.0 / 24;
  static const double defaultSunset = 18.0 / 24;
  static const double defaultMaghrib = 18.0 / 24;
  static const double defaultIsha = 18.0 / 24;
  static MinuteOrAngleDouble defaultTimeImask = 10.min();
  static MinuteOrAngleDouble defaultTimeDhuhr = 0.min();

  /// Variant of pray times calculation method
  CalculationMethod method;

  /// Gregorian calendar year, e.g. 2020
  late final int year;

  /// Gregorian calendar month of year, 1-12 (NOT zero-indexed)
  late final int month;

  /// Gregorian calendar day of month, 1-31
  late final int dayOfMonth;

  /// Time zone offset in hours, for GMT-1:00 it is -1, for GMT+3:30 it is 3.5
  double offset;

  /// Coordinate on earth
  Coordinates coordinates;

  /// Asr calculation method, can be either AsrMethod.Standard or AsrMethod.Hanafi
  AsrMethod asrMethod;

  /// Correcting used for high latitudes places. Default can be HighLatitudesMethod.NightMiddle
  HighLatitudesMethod highLatitudesMethod;

  /// Midnight calculation method. Pass null to choose based on
  MidnightMethod? midnightMethod;

  late final DateTime dateTime;

  /// Imsak, time fasting starts in Ramadan. A real number [0-24), portion of a day.
  late final double imsak;

  /// Fajr or dawn (Adhan). A real number [0-24), portion of a day.
  late final double fajr;

  /// Sunrise. A real number [0-24), portion of a day.
  late final double sunrise;

  /// Dhuhr or midday (Adhan). A real number [0-24), portion of a day.
  late final double dhuhr;

  /// Asr or afternoon (Adhan). A real number [0-24), portion of a day.
  late final double asr;

  /// Sunset. A real number [0-24), portion of a day.
  late final double sunset;

  /// Maghrib or sunset (Adhan). A real number [0-24), portion of a day.
  late final double maghrib;

  /// Isha or night (Adhan). A real number [0-24), portion of a day.
  late final double isha;

  /// Midnight. A real number [0-24), portion of a day.
  late final double midnight;

  PrayTimeModel get imsakModel => PrayTimeModel(dateTime, imsak);

  PrayTimeModel get fajrModel => PrayTimeModel(dateTime, fajr);

  PrayTimeModel get sunriseModel => PrayTimeModel(dateTime, sunrise);

  PrayTimeModel get dhuhrModel => PrayTimeModel(dateTime, dhuhr);

  PrayTimeModel get asrModel => PrayTimeModel(dateTime, asr);

  PrayTimeModel get sunsetModel => PrayTimeModel(dateTime, sunset);

  PrayTimeModel get maghribModel => PrayTimeModel(dateTime, maghrib);

  PrayTimeModel get ishaModel => PrayTimeModel(dateTime, isha);

  PrayTimeModel get midnightModel => PrayTimeModel(dateTime, midnight);

  List<PrayTimeModel> get prayTimesList => [
        imsakModel,
        fajrModel,
        sunriseModel,
        dhuhrModel,
        asrModel,
        sunsetModel,
        maghribModel,
        ishaModel,
        midnightModel,
      ];

  PrayTimes({
    required this.method,
    required DateTime dateTime,
    required this.offset,
    required this.coordinates,
    required this.asrMethod,
    required this.highLatitudesMethod,
    this.midnightMethod,
  }) {
    this.dateTime = DateTime(dateTime.year, dateTime.month, dateTime.day);
    year = dateTime.year;
    month = dateTime.month;
    dayOfMonth = dateTime.day;

    final jdate = _julian(year, month, dayOfMonth) - coordinates.longitude / (15 * 24);

    // compute prayer times at given julian date
    var imsak = _sunAngleTime(jdate, defaultTimeImask, defaultImask, true, coordinates);
    var fajr = _sunAngleTime(jdate, method.fajr, defaultFajr, true, coordinates);
    final riseAngle = _riseSetAngle(coordinates); // Sun angle for sunset/sunrise
    var sunrise = _sunAngleTime(jdate, riseAngle, defaultSunrise, true, coordinates);
    var dhuhr = _midDay(jdate, defaultDhuhr);
    var asr = _asrTime(jdate, asrMethod.asrFactor, defaultAsr, coordinates);
    var sunset = _sunAngleTime(jdate, riseAngle, defaultSunset, false, coordinates);
    var maghrib = _sunAngleTime(jdate, method.maghrib, defaultMaghrib, false, coordinates);
    var isha = _sunAngleTime(jdate, method.isha, defaultIsha, false, coordinates);

    // Adjust times
    final addToAll = offset - coordinates.longitude / 15;
    imsak += addToAll;
    fajr += addToAll;
    sunrise += addToAll;
    dhuhr += addToAll;
    asr += addToAll;
    sunset += addToAll;
    maghrib += addToAll;
    isha += addToAll;
    if (highLatitudesMethod != HighLatitudesMethod.none) {
      // adjust times for locations in higher latitudes
      final nightTime = _timeDiff(sunset, sunrise);
      imsak = _adjustHLTime(highLatitudesMethod, imsak, sunrise, defaultTimeImask.value, nightTime, true);
      fajr = _adjustHLTime(highLatitudesMethod, fajr, sunrise, method.fajr.value, nightTime, true);
      isha = _adjustHLTime(highLatitudesMethod, isha, sunset, method.isha.value, nightTime);
      maghrib = _adjustHLTime(highLatitudesMethod, maghrib, sunset, method.maghrib.value, nightTime);
    }
    if (defaultTimeImask.isMinutes) {
      imsak = fajr - defaultTimeImask.value / 60;
    }
    if (method.maghrib.isMinutes) {
      maghrib = sunset + method.maghrib.value / 60;
    }
    if (method.isha.isMinutes) {
      isha = maghrib + method.isha.value / 60;
    }
    dhuhr += defaultTimeDhuhr.value / 60;

    final midnight = switch (midnightMethod?.method ?? method.defaultMidnight.method) {
      MidnightMethodType.midSunsetToSunrise => sunset + _timeDiff(sunset, sunrise) / 2,
      MidnightMethodType.midSunsetToFajr => sunset + _timeDiff(sunset, fajr) / 2,
      MidnightMethodType.midMaghribToSunrise => maghrib + _timeDiff(maghrib, sunrise) / 2,
      MidnightMethodType.midMaghribToFajr => maghrib + _timeDiff(maghrib, fajr) / 2,
      _ => throw Exception(),
    };

    this.imsak = _fixHour(imsak);
    this.fajr = _fixHour(fajr);
    this.sunrise = _fixHour(sunrise);
    this.dhuhr = _fixHour(dhuhr);
    this.asr = _fixHour(asr);
    this.sunset = _fixHour(sunset);
    this.maghrib = _fixHour(maghrib);
    this.isha = _fixHour(isha);
    this.midnight = _fixHour(midnight);
  }

  // compute mid-day time
  double _midDay(double jdate, double time) => _fixHour(12 - _sunPosition(jdate + time).equation);

  // compute the time at which sun reaches a specific angle below horizon
  double _sunAngleTime(
    double jdate,
    MinuteOrAngleDouble angle,
    double time,
    bool ccw,
    Coordinates coordinates,
  ) {
    // TODO: the below assert should be considered
    // if (angle.isMinute()) throw new IllegalArgumentException("angle argument must be degree, not minute!");
    final decl = _sunPosition(jdate + time).declination;
    final noon = _midDay(jdate, time).toRadians();
    final t = math.acos((-math.sin(angle.value.toRadians()) - math.sin(decl) * math.sin(coordinates.latitude.toRadians())) /
            (math.cos(decl) * math.cos(coordinates.latitude.toRadians()))) /
        15;
    return (noon + (ccw ? -t : t)).toDegrees();
  }

  // compute asr time
  double _asrTime(double jdate, double factor, double time, Coordinates coordinates) {
    final decl = _sunPosition(jdate + time).declination;
    final angle = -math.atan(1 / (factor + math.tan((coordinates.latitude.toRadians() - decl).abs())));
    return _sunAngleTime(jdate, angle.toDegrees().deg(), time, false, coordinates);
  }

  // compute declination angle of sun and equation of time
  // Ref: http://aa.usno.navy.mil/faq/docs/SunApprox.php
  _DeclEqt _sunPosition(double jd) {
    final D = jd - 2451545;
    final g = (357.529 + .98560028 * D) % 360;
    final q = (280.459 + .98564736 * D) % 360;
    final L = (q + 1.915 * math.sin(g.toRadians()) + .020 * math.sin((2 * g).toRadians())) % 360;

    // weird!
    // double R = 1.00014 - 0.01671 * Math.cos(dtr(g)) - 0.00014 *
    // Math.cos(dtr(2d * g));
    final e = 23.439 - .00000036 * D;
    final RA = math.atan2(math.cos(e.toRadians()) * math.sin(L.toRadians()), math.cos(L.toRadians())).toDegrees() / 15;
    final eqt = q / 15 - _fixHour(RA);
    final decl = math.asin(math.sin(e.toRadians()) * math.sin(L.toRadians()));
    return _DeclEqt(decl, eqt);
  }

  // convert Gregorian date to Julian day
  // Ref: Astronomical Algorithms by Jean Meeus
  double _julian(int year, int month, int day) {
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final A = (year / 100.0).floor();
    final B = 2 - A + (A / 4).floor();
    return (365.25 * (year + 4716)).floor() + (30.6001 * (month + 1)).floor() + day + B - 1524.5;
  }

  // Section 2!! (Compute Prayer Time in JS code)
  //
  // return sun angle for sunset/sunrise
  MinuteOrAngleDouble _riseSetAngle(Coordinates coordinates) {
    // var earthRad = 6371009; // in meters
    // var angle = DMath.arccos(earthRad/(earthRad+ elv));
    final angle = .0347 * math.sqrt(math.max(coordinates.elevation, 0.0)); // an approximation
    return (.833 + angle).deg();
  }

  // adjust a time for higher latitudes
  double _adjustHLTime(
    HighLatitudesMethod highLatMethod,
    double time,
    double base,
    double angle,
    double night, [
    bool ccw = false,
  ]) {
    final portion = _nightPortion(highLatMethod, angle, night);
    final timeDiff = ccw ? _timeDiff(time, base) : _timeDiff(base, time);
    if (timeDiff > portion) {
      time = base + (ccw ? -portion : portion);
    }
    return time;
  }

  // the night portion used for adjusting times in higher latitudes
  double _nightPortion(HighLatitudesMethod method, double angle, double night) {
    return switch (method) {
      HighLatitudesMethod.angleBased => 1.0 / 60 * angle * night,
      HighLatitudesMethod.oneSeventh => 1.0 / 7 * night,
      _ => .5 * night,
    };
  }

  // compute the difference between two times
  double _timeDiff(double time1, double time2) => _fixHour(time2 - time1);

  double _fixHour(double a) {
    var result = a % 24;
    return result < 0 ? 24 + result : result;
  }
}

extension DoubleToRadians on double {
  double toRadians() => this * math.pi / 180;

  double toDegrees() => this * 180 / math.pi;
}

class _DeclEqt {
  final double declination;
  final double equation;

  _DeclEqt(this.declination, this.equation);
}
