import 'dart:typed_data';

import 'package:flutter/material.dart';

class BadgeGeneratedSuccessScreen extends StatelessWidget {
  const BadgeGeneratedSuccessScreen({super.key, this.onNext});

  /// Optional callback – if not provided it will just pop the screen.
  final VoidCallback? onNext;

  static const Color _brandGreen = Color(0xFF28A938);
  static const Color _brandBrown = Color(0xFF8B5A23);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Tick icon
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: _brandGreen.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 40,
                    color: _brandGreen,
                  ),
                ),
                const SizedBox(height: 24),

                // "Thank You!"
                Text(
                  'Thank You!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _brandGreen,
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Message
                Text(
                  'Your Badge Is Successfully Generated.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 80),

                // Next button
                SizedBox(
                  width: 220,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 4,
                      backgroundColor: _brandBrown,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      if (onNext != null) {
                        onNext!();
                      } else {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text(
                      'Next',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
