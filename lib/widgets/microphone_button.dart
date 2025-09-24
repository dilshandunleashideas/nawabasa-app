import 'package:flutter/material.dart';

class MicrophoneButton extends StatelessWidget {
  final bool isListening;
  final bool isEnabled;
  final Color themeColor;
  final VoidCallback onPressed;
  final AnimationController pulseController;

  const MicrophoneButton({
    super.key,
    required this.isListening,
    required this.isEnabled,
    required this.themeColor,
    required this.onPressed,
    required this.pulseController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: isListening
                ? [
                    BoxShadow(
                      color: themeColor.withValues(alpha: 0.3),
                      blurRadius: 20 + (pulseController.value * 10),
                      spreadRadius: 5 + (pulseController.value * 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Material(
            color: isEnabled ? themeColor : Colors.grey.shade400,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isEnabled ? onPressed : null,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isListening ? Icons.mic : Icons.mic_none,
                      key: ValueKey(isListening),
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}