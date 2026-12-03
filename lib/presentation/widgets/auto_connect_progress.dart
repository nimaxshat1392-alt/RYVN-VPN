import 'package:flutter/material.dart';

class AutoConnectProgress extends StatelessWidget {
  final String stage;
  final int percent;

  const AutoConnectProgress({
    super.key,
    required this.stage,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            value: percent / 100,
            strokeWidth: 4,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          stage,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
