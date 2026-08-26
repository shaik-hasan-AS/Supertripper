class NavInstruction {
  final String direction; // L, R, S, U, A, O1, etc.
  final int distanceMeters;
  final String streetName;
  final int speed;
  final String time;

  NavInstruction({
    required this.direction,
    required this.distanceMeters,
    required this.streetName,
    required this.speed,
    required this.time,
  });

  String get distanceText {
    if (distanceMeters < 1000) return '$distanceMeters m';
    final kilometers = distanceMeters / 1000;
    final precision = kilometers >= 10 ? 0 : 1;
    return '${kilometers.toStringAsFixed(precision)} km';
  }

  String get packetDistanceText => distanceText.replaceAll(' ', '');

  NavInstruction copyWith({
    String? direction,
    int? distanceMeters,
    String? streetName,
    int? speed,
    String? time,
  }) {
    return NavInstruction(
      direction: direction ?? this.direction,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      streetName: streetName ?? this.streetName,
      speed: speed ?? this.speed,
      time: time ?? this.time,
    );
  }

  String toBlePacket() {
    final safeStreetName = streetName.replaceAll('|', ' ');
    return '$direction|$packetDistanceText|$safeStreetName|$speed|$time';
  }

  factory NavInstruction.empty() {
    return NavInstruction(
      direction: 'S',
      distanceMeters: 0,
      streetName: 'Choose a destination',
      speed: 0,
      time: '00:00',
    );
  }
}
