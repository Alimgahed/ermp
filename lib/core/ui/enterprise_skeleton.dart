import 'package:flutter/material.dart';

class EnterpriseSkeleton extends StatefulWidget {
  const EnterpriseSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<EnterpriseSkeleton> createState() => _EnterpriseSkeletonState();
}

class _EnterpriseSkeletonState extends State<EnterpriseSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: const Alignment(-2, 0),
              end: const Alignment(2, 0),
              colors: [
                Colors.black.withValues(alpha: 0.03),
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.03),
              ],
              stops: [
                _controller.value - 0.3,
                _controller.value,
                _controller.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }
}
