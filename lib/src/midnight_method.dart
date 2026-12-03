enum MidnightMethodType {
  midSunsetToSunrise,
  midSunsetToFajr,
  midMaghribToSunrise,
  midMaghribToFajr,
}

class MidnightMethod {
  /// Is the method can only be only meaningful in Jafari where Sunset and Maghrib are different
  late final bool isJafariOnly;
  late final method;

  /// Mid Sunset to Sunrise, Non-Jafari's default
  MidnightMethod.midSunsetToSunrise() {
    isJafariOnly = false;
    method = MidnightMethodType.midSunsetToSunrise;
  }

  /// Mid Sunset to Fajr, Jafari's default
  MidnightMethod.midSunsetToFajr() {
    isJafariOnly = false;
    method = MidnightMethodType.midSunsetToFajr;
  }

  /// Mid Maghrib to Sunrise
  MidnightMethod.midMaghribToSunrise() {
    isJafariOnly = true;
    method = MidnightMethodType.midMaghribToSunrise;
  }

  /// Mid Maghrib to Fajr
  MidnightMethod.midMaghribToFajr() {
    isJafariOnly = true;
    method = MidnightMethodType.midMaghribToFajr;
  }

  static MidnightMethod find(MidnightMethodType type) {
    return switch (type) {
      MidnightMethodType.midSunsetToFajr => MidnightMethod.midSunsetToFajr(),
      MidnightMethodType.midSunsetToSunrise => MidnightMethod.midSunsetToSunrise(),
      MidnightMethodType.midMaghribToFajr => MidnightMethod.midMaghribToFajr(),
      MidnightMethodType.midMaghribToSunrise => MidnightMethod.midMaghribToSunrise(),
    };
  }
}
