import 'package:flutter/material.dart';

/// Reusable iPhone-like frame wrapper. On desktop (width > 600) it draws
/// the device frame and places [builder]'s content inside it. On mobile, it
/// just returns the content directly.
class FramedScaffold extends StatelessWidget {
  final WidgetBuilder builder;
  const FramedScaffold({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 600;
        final double frameWidth = isDesktop ? 390 : constraints.maxWidth;
        final double frameHeight = isDesktop ? 844 : constraints.maxHeight;

        final Widget content = builder(context);

        if (!isDesktop) {
          // No outer chrome on small screens; render content as-is
          return content;
        }

        return Scaffold(
          backgroundColor: const Color(0xFF1A1A1A),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: const [
                  Color(0xFF1A1A1A),
                  Color(0xFF2C2C2C),
                  Color(0xFF3A3A3A),
                  Color(0xFFD4C5B0),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Center(
              child: Container(
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(45),
                  border: Border.all(
                    color: const Color(0xFF1C1C1E),
                    width: 8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 60,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(37),
                  child: Stack(
                    children: [
                      // Notch
                      Positioned(
                        top: 0,
                        left: frameWidth * 0.3,
                        right: frameWidth * 0.3,
                        child: Container(
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1C1C1E),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(15),
                              bottomRight: Radius.circular(15),
                            ),
                          ),
                        ),
                      ),
                      // Inner content
                      Positioned(
                        top: 30,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: content,
                      ),
                    ],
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
