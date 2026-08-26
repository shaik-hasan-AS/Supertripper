import 'dart:async';

import 'package:flutter/material.dart';
import '../models/nav_instruction.dart';

class MockSimulator extends StatefulWidget {
  final List<NavInstruction> routeSteps;
  final Function(NavInstruction) onInstructionChanged;

  const MockSimulator({
    super.key,
    required this.routeSteps,
    required this.onInstructionChanged,
  });

  @override
  State<MockSimulator> createState() => _MockSimulatorState();
}

class _MockSimulatorState extends State<MockSimulator> {
  int _currentIndex = 0;
  double _mockSpeed = 45;
  int _remainingMeters = 0;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(MockSimulator oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the route changed, reset to step 0
    if (widget.routeSteps != oldWidget.routeSteps) {
      _timer?.cancel();
      _currentIndex = 0;
      _remainingMeters = widget.routeSteps.isEmpty
          ? 0
          : widget.routeSteps.first.distanceMeters;
      _isRunning = false;
      if (widget.routeSteps.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _updateParent();
        });
      }
    }
  }

  void _updateParent() {
    if (widget.routeSteps.isEmpty) return;
    final base = widget.routeSteps[_currentIndex];
    widget.onInstructionChanged(
      base.copyWith(
        distanceMeters: _remainingMeters,
        speed: _mockSpeed.toInt(),
        time: _currentTime(),
      ),
    );
  }

  void _nextStep() {
    if (widget.routeSteps.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.routeSteps.length;
      _remainingMeters = widget.routeSteps[_currentIndex].distanceMeters;
    });
    _updateParent();
  }

  void _toggleSimulation() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || widget.routeSteps.isEmpty) return;
    final metersPerSecond = (_mockSpeed / 3.6).round().clamp(1, 1000);

    if (_remainingMeters <= metersPerSecond) {
      if (_currentIndex == widget.routeSteps.length - 1) {
        _timer?.cancel();
        setState(() {
          _remainingMeters = 0;
          _isRunning = false;
        });
        _updateParent();
        return;
      }
      setState(() {
        _currentIndex++;
        _remainingMeters = widget.routeSteps[_currentIndex].distanceMeters;
      });
    } else {
      setState(() => _remainingMeters -= metersPerSecond);
    }
    _updateParent();
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _currentIndex = 0;
      _remainingMeters = widget.routeSteps.first.distanceMeters;
      _isRunning = false;
    });
    _updateParent();
  }

  String _currentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.routeSteps.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Enter a destination to load a route.'),
        ),
      );
    }

    final currentInstruction = widget.routeSteps[_currentIndex];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dev Tool: Route Simulator',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Current Step: ${_currentIndex + 1}/${widget.routeSteps.length}',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt),
                      tooltip: 'Reset simulation',
                    ),
                    ElevatedButton.icon(
                      onPressed: _toggleSimulation,
                      icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_isRunning ? 'Pause' : 'Start'),
                    ),
                    IconButton(
                      onPressed: _nextStep,
                      icon: const Icon(Icons.skip_next),
                      tooltip: 'Next turn',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Simulate Speed:'),
            Slider(
              value: _mockSpeed,
              min: 0,
              max: 120,
              divisions: 12,
              label: '${_mockSpeed.toInt()} km/h',
              onChanged: (val) {
                setState(() => _mockSpeed = val);
                _updateParent();
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey.shade200,
              width: double.infinity,
              child: Text(
                'Virtual Device Packet:\n${currentInstruction.copyWith(distanceMeters: _remainingMeters, speed: _mockSpeed.toInt(), time: _currentTime()).toBlePacket()}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
