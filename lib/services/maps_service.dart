import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/nav_instruction.dart';
import '../utils/maneuver_parser.dart';

class MapsService {
  MapsService({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();

  static final Uri _routesEndpoint = Uri.parse(
    'https://routes.googleapis.com/directions/v2:computeRoutes',
  );

  final String apiKey;
  final http.Client _client;

  Future<List<NavInstruction>> getDirections(
    String origin,
    String destination,
  ) async {
    if (apiKey.trim().isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw const MapsServiceException(
        'Add GOOGLE_MAPS_API_KEY to .env before requesting a route.',
      );
    }

    final response = await _client.post(
      _routesEndpoint,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': apiKey,
        'X-Goog-FieldMask': [
          'routes.legs.steps.distanceMeters',
          'routes.legs.steps.navigationInstruction',
        ].join(','),
      },
      body: jsonEncode({
        'origin': {'address': origin},
        'destination': {'address': destination},
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
        'languageCode': 'en-US',
        'units': 'METRIC',
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MapsServiceException(_readApiError(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const MapsServiceException('Google returned an invalid route.');
    }

    return parseRoutesResponse(decoded);
  }

  static List<NavInstruction> parseRoutesResponse(
    Map<String, dynamic> response,
  ) {
    final routes = response['routes'];
    if (routes is! List || routes.isEmpty) {
      throw const MapsServiceException('No driving route was found.');
    }

    final firstRoute = routes.first;
    if (firstRoute is! Map<String, dynamic>) {
      throw const MapsServiceException('Google returned an invalid route.');
    }

    final instructions = <NavInstruction>[];
    final legs = firstRoute['legs'];
    if (legs is List) {
      for (final leg in legs.whereType<Map<String, dynamic>>()) {
        final steps = leg['steps'];
        if (steps is! List) continue;

        for (final step in steps.whereType<Map<String, dynamic>>()) {
          final navigation = step['navigationInstruction'];
          final navigationData = navigation is Map<String, dynamic>
              ? navigation
              : const <String, dynamic>{};
          final distanceMeters = (step['distanceMeters'] as num?)?.round() ?? 0;
          final text = navigationData['instructions'] as String?;

          instructions.add(
            NavInstruction(
              direction: ManeuverParser.parse(
                navigationData['maneuver'] as String?,
              ),
              distanceMeters: distanceMeters,
              streetName: text?.trim().isNotEmpty == true
                  ? text!.trim()
                  : 'Continue on route',
              speed: 0,
              time: _currentTime(),
            ),
          );
        }
      }
    }

    if (instructions.isEmpty) {
      throw const MapsServiceException(
        'The route contains no navigation steps.',
      );
    }

    return [
      ...instructions,
      NavInstruction(
        direction: 'A',
        distanceMeters: 0,
        streetName: 'Arrived at destination',
        speed: 0,
        time: _currentTime(),
      ),
    ];
  }

  static String _readApiError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final error = body['error'];
        if (error is Map<String, dynamic> && error['message'] is String) {
          return error['message'] as String;
        }
      }
    } on FormatException {
      // Fall through to the status-based message.
    }
    return 'Route request failed (${response.statusCode}).';
  }

  static String _currentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }
}

class MapsServiceException implements Exception {
  const MapsServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
