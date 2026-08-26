import 'package:flutter_test/flutter_test.dart';
import 'package:supertripper/models/nav_instruction.dart';

void main() {
  test('formats meters and kilometers for the display', () {
    final meters = NavInstruction(
      direction: 'L',
      distanceMeters: 350,
      streetName: 'MG Road',
      speed: 45,
      time: '14:30',
    );
    final kilometers = meters.copyWith(distanceMeters: 1250);

    expect(meters.distanceText, '350 m');
    expect(kilometers.distanceText, '1.3 km');
  });

  test('creates a compact, delimiter-safe virtual device packet', () {
    final instruction = NavInstruction(
      direction: 'R',
      distanceMeters: 1250,
      streetName: 'Anna|Salai',
      speed: 60,
      time: '14:35',
    );

    expect(instruction.toBlePacket(), 'R|1.3km|Anna Salai|60|14:35');
  });
}
