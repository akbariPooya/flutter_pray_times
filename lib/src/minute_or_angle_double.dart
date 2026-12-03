class MinuteOrAngleDouble {
  final double value;
  final bool isMinutes;

  MinuteOrAngleDouble(this.value, this.isMinutes);
}

extension IntMinuteOrAngleDouble on int {
  MinuteOrAngleDouble min() {
    return MinuteOrAngleDouble(toDouble(), true);
  }
}

extension NumMinuteOrAngleDouble on num {
  MinuteOrAngleDouble deg() {
    return MinuteOrAngleDouble(toDouble(), false);
  }
}
