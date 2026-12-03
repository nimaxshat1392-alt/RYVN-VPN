import 'package:flutter/material.dart';

class ConnectButton extends StatefulWidget {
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
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isConnected ? const Color(0xFF00E5FF) : Colors.grey.shade600;
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            if (widget.isConnected)
              ...List.generate(3, (index) {
                return Container(
                  width: 160 * _pulseAnimation.value * (1 + index * 0.2),
                  height: 160 * _pulseAnimation.value * (1 + index * 0.2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.3 - (index * 0.1)),
                      width: 2,
                    ),
                  ),
                );
              }),
            GestureDetector(
              onTap: widget.isBusy ? null : widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: widget.isConnected
                        ? [const Color(0xFF00E5FF), const Color(0xFF007AFF)]
                        : [Colors.grey.shade700, Colors.grey.shade900],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: widget.isBusy
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Icon(
                          widget.isConnected ? Icons.shield : Icons.power_settings_new,
                          size: 64,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
