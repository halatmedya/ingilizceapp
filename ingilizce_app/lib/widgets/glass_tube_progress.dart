import 'package:flutter/material.dart';

/// A glossy, glass-tube style progress bar with an animated yellow fill.
class GlassTubeProgress extends StatelessWidget {
  final double begin; // 0..1
  final double end; // 0..1
  final Duration duration;
  final double height;
  final BorderRadius borderRadius;

  const GlassTubeProgress({
    super.key,
    required this.begin,
    required this.end,
    this.duration = const Duration(milliseconds: 500),
    this.height = 14,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: begin.clamp(0.0, 1.0), end: end.clamp(0.0, 1.0)),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            // Outer glass tube with subtle gradient and border
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x66FFFFFF),
                Color(0x33FFFFFF),
                Color(0x1A000000),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
            boxShadow: const [
              BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2)),
            ],
            color: const Color(0x22FFFFFF),
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background tint
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0x11FFFFF0),
                        Color(0x11000000),
                      ],
                    ),
                  ),
                ),
                // Fill
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: value.isNaN ? 0 : value.clamp(0.0, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xFFFFF176), // light yellow
                            Color(0xFFFFD54F), // yellow
                            Color(0xFFFFC107), // amber
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Gloss highlight
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x66FFFFFF),
                            Color(0x11FFFFFF),
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.35, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
