import 'package:flutter/material.dart';

class ThreeDotLoader extends StatefulWidget {
  final Color color;
  final double dotSize;
  final double spacing;
  final Duration duration;

  const ThreeDotLoader({
    super.key,
    this.color = const Color(0xFF0052CC), // Your theme color
    this.dotSize = 10.0,
    this.spacing = 6.0,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<ThreeDotLoader> createState() => _ThreeDotLoaderState();
}

class _ThreeDotLoaderState extends State<ThreeDotLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        // Stagger animation timing for each dot: 0ms, 200ms, 400ms
        final double startInterval = index * 0.2;
        final double endInterval = startInterval + 0.6;

        final Animation<double> animation = TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(begin: 0.0, end: -10.0)
                .chain(CurveTween(curve: Curves.easeOutQuad)),
            weight: 50.0,
          ),
          TweenSequenceItem(
            tween: Tween<double>(begin: -10.0, end: 0.0)
                .chain(CurveTween(curve: Curves.easeInQuad)),
            weight: 50.0,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              startInterval,
              endInterval > 1.0 ? 1.0 : endInterval,
              curve: Curves.linear,
            ),
          ),
        );

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, animation.value),
              child: child,
            );
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
            width: widget.dotSize,
            height: widget.dotSize,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}