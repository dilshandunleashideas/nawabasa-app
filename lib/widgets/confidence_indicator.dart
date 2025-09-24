import 'package:flutter/material.dart';

class ConfidenceIndicator extends StatelessWidget {
  final double confidence;

  const ConfidenceIndicator({
    super.key,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (confidence * 100).round();
    
    Color getConfidenceColor() {
      if (confidence >= 0.8) return Colors.green;
      if (confidence >= 0.6) return Colors.orange;
      return Colors.red;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 16,
            color: getConfidenceColor(),
          ),
          const SizedBox(width: 8),
          Text(
            'Confidence: $percentage%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: getConfidenceColor(),
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            height: 4,
            child: LinearProgressIndicator(
              value: confidence,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(getConfidenceColor()),
            ),
          ),
        ],
      ),
    );
  }
}