import 'package:flutter/material.dart';

class ConnectButton extends StatelessWidget {
  final bool isConnected;
  final bool isBusy;
  final VoidCallback onTap;

  const ConnectButton({
    super.key,
    required this.isConnected,
    required this.isBusy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isConnected ? Colors.green : Colors.grey;
    return GestureDetector(
      onTap: isBusy ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color, width: 3),
        ),
        child: Center(
          child: isBusy
              ? const CircularProgressIndicator()
              : Icon(
                  isConnected ? Icons.shield : Icons.shield_outlined,
                  size: 64,
                  color: color,
                ),
        ),
      ),
    );
  }
}
