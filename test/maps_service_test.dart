import 'package:flutter_test/flutter_test.dart';
import 'package:supertripper/services/maps_service.dart';

void main() {
  test('parses Routes API steps and appends arrival', () {
    final instructions = MapsService.parseRoutesResponse({
      'routes': [
        {
          'legs': [
            {
              'steps': [
                {
                  'distanceMeters': 420,
                  'navigationInstruction': {
                    'maneuver': 'STRAIGHT',
                    'instructions': 'Continue on Main Road',
                  },
                },
                {
                  'distanceMeters': 180,
                  'navigationInstruction': {
                    'maneuver': 'TURN_LEFT',
                    'instructions': 'Turn left onto Market Street',
                  },
                },
              ],
            },
          ],
        },
      ],
    });

    expect(instructions, hasLength(3));
    expect(instructions.first.direction, 'S');
    expect(instructions.first.distanceMeters, 420);
    expect(instructions[1].direction, 'L');
    expect(instructions.last.direction, 'A');
  });

  test('rejects a response without routes', () {
    expect(
      () => MapsService.parseRoutesResponse(const {'routes': []}),
      throwsA(isA<MapsServiceException>()),
    );
  });
}
