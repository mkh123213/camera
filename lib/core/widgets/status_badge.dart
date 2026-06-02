import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  static const _config = <String, ({String label, Color color})>{
    'planning': (label: 'Planning', color: Colors.blue),
    'ongoing': (label: 'Ongoing', color: Colors.green),
    'paused': (label: 'Paused', color: Colors.amber),
    'delayed': (label: 'Delayed', color: Colors.red),
    'completed': (label: 'Completed', color: Colors.teal),
    'not_started': (label: 'Not Started', color: Colors.grey),
    'foundation': (label: 'Foundation', color: Colors.orange),
    'structural': (label: 'Structural', color: Colors.deepOrange),
    'mep': (label: 'MEP', color: Colors.purple),
    'finishing': (label: 'Finishing', color: Colors.blue),
    'quality_assurance': (label: 'QA', color: Colors.cyan),
    'pending': (label: 'Pending', color: Colors.amber),
    'approved': (label: 'Approved', color: Colors.green),
    'rejected': (label: 'Rejected', color: Colors.red),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = _config[status] ?? (label: status, color: Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cfg.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cfg.color.withValues(alpha: 0.3)),
      ),
      child: Text(
        cfg.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: cfg.color,
        ),
      ),
    );
  }
}
