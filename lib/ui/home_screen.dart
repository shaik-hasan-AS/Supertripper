import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/nav_instruction.dart';
import '../services/maps_service.dart';
import 'companion_display.dart';
import 'mock_simulator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destController = TextEditingController();
  bool _isLoading = false;

  // Starting with an empty route and default instruction
  List<NavInstruction> _currentRoute = [];
  NavInstruction _currentInstruction = NavInstruction.empty();
  bool _virtualDisplayEnabled = true;

  late final MapsService _mapsService = MapsService(
    apiKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
  );

  @override
  void dispose() {
    _originController.dispose();
    _destController.dispose();
    super.dispose();
  }

  void _fetchRoute() async {
    if (_originController.text.trim().isEmpty ||
        _destController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both an origin and destination.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final route = await _mapsService.getDirections(
        _originController.text.trim(),
        _destController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _currentRoute = route;
        if (route.isNotEmpty) {
          _currentInstruction = route.first;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Route found: ${route.length} steps')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _loadDemoRoute() {
    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
    final route = [
      NavInstruction(
        direction: 'S',
        distanceMeters: 420,
        streetName: 'Continue on Main Road',
        speed: 0,
        time: time,
      ),
      NavInstruction(
        direction: 'L',
        distanceMeters: 180,
        streetName: 'Turn left onto Market Street',
        speed: 0,
        time: time,
      ),
      NavInstruction(
        direction: 'R',
        distanceMeters: 750,
        streetName: 'Turn right onto Ring Road',
        speed: 0,
        time: time,
      ),
      NavInstruction(
        direction: 'A',
        distanceMeters: 0,
        streetName: 'Arrived at destination',
        speed: 0,
        time: time,
      ),
    ];

    setState(() {
      _currentRoute = route;
      _currentInstruction = route.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tripper Nav'),
        actions: [
          IconButton(
            icon: Icon(
              _virtualDisplayEnabled
                  ? Icons.monitor_heart
                  : Icons.monitor_heart_outlined,
            ),
            color: _virtualDisplayEnabled ? Colors.green : Colors.grey,
            onPressed: () {
              setState(() => _virtualDisplayEnabled = !_virtualDisplayEnabled);
            },
            tooltip: 'Toggle virtual display',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _originController,
              decoration: InputDecoration(
                labelText: 'Starting point',
                prefixIcon: const Icon(Icons.trip_origin),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _destController,
              decoration: InputDecoration(
                hintText: 'Enter destination...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: _isLoading
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.directions),
                  onPressed: _isLoading ? null : _fetchRoute,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _fetchRoute(),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadDemoRoute,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Load offline demo route'),
            ),
            const SizedBox(height: 32),

            // Companion Display Mirror
            const Text(
              'Companion Display',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            CompanionDisplay(
              instruction: _currentInstruction,
              isConnected: _virtualDisplayEnabled,
            ),

            const SizedBox(height: 48),

            // Mock Simulator
            MockSimulator(
              routeSteps: _currentRoute,
              onInstructionChanged: (instruction) {
                setState(() {
                  _currentInstruction = instruction;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
