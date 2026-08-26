import 'package:flutter_test/flutter_test.dart';
import 'package:supertripper/utils/maneuver_parser.dart';

void main() {
  test('parses Google Routes maneuver enum values', () {
    expect(ManeuverParser.parse('TURN_LEFT'), 'L');
    expect(ManeuverParser.parse('TURN_SLIGHT_RIGHT'), 'R');
    expect(ManeuverParser.parse('U_TURN_LEFT'), 'U');
    expect(ManeuverParser.parse('ROUNDABOUT_RIGHT'), 'O1');
    expect(ManeuverParser.parse('DEPART'), 'S');
    expect(ManeuverParser.parse('DESTINATION'), 'A');
  });
}
