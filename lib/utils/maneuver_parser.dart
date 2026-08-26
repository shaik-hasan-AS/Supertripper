class ManeuverParser {
  /// Converts a Google Maps maneuver string into a Tripper-compatible code
  static String parse(String? maneuver) {
    if (maneuver == null) return 'S'; // Default to straight

    final m = maneuver.toLowerCase().replaceAll(RegExp(r'[-_\s]'), '');

    // Roundabouts
    if (m.contains('roundabout')) {
      // Extract exit number if possible (e.g. roundabout-right, or html_instructions say "take 2nd exit")
      // For now, default to O1 if we can't determine
      return 'O1';
    }

    if (m.contains('uturn')) return 'U';

    if (m.contains('left')) {
      if (m.contains('slight')) return 'L'; // Could make a 'SL' code later
      if (m.contains('sharp')) return 'L';
      return 'L';
    }

    if (m.contains('right')) {
      if (m.contains('slight')) return 'R'; // Could make a 'SR' code later
      if (m.contains('sharp')) return 'R';
      return 'R';
    }

    if (m.contains('straight') || m.contains('depart')) return 'S';

    if (m.contains('destination')) return 'A';

    // Unknown maneuver defaults to straight
    return 'S';
  }
}
