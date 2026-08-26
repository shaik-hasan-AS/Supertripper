import 'package:flutter/material.dart';
import '../models/nav_instruction.dart';

class CompanionDisplay extends StatelessWidget {
  final NavInstruction instruction;
  final bool isConnected;

  const CompanionDisplay({
    super.key,
    required this.instruction,
    this.isConnected = true,
  });

  IconData _getIconForDirection(String direction) {
    if (direction.startsWith('O')) return Icons.sync; // Roundabout
    switch (direction) {
      case 'L':
        return Icons.turn_left;
      case 'R':
        return Icons.turn_right;
      case 'U':
        return Icons.u_turn_left;
      case 'A':
        return Icons.place;
      case 'S':
      default:
        return Icons.straight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade800, width: 2),
      ),
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Status / Time / Speed
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                isConnected
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled,
                color: isConnected ? Colors.blue : Colors.red,
                size: 16,
              ),
              Flexible(
                child: Text(
                  '${instruction.speed} km/h | ${instruction.time}',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          // Main Arrow
          Icon(
            _getIconForDirection(instruction.direction),
            color: Colors.white,
            size: 80,
          ),
          // Distance
          Text(
            instruction.distanceText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Street Name
          Text(
            instruction.streetName,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
