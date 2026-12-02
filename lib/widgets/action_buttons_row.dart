
import 'package:flutter/material.dart';

class ActionButtonsRow extends StatelessWidget {
  final String primaryText;
  final String secondaryText;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  const ActionButtonsRow({
    super.key,
    required this.primaryText,
    required this.secondaryText,
    required this.onPrimary,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: onPrimary,
            child: Text(primaryText),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: onSecondary,
            child: Text(secondaryText),
          ),
        ),
      ],
    );
  }
}
