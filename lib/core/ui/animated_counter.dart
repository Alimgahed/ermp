import 'package:flutter/material.dart';

class AnimatedCounter extends ImplicitlyAnimatedWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    super.duration = const Duration(milliseconds: 1500),
    super.curve = Curves.fastOutSlowIn,
  });

  final double value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  @override
  ImplicitlyAnimatedWidgetState<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends AnimatedWidgetBaseState<AnimatedCounter> {
  Tween<double>? _value;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _value = visitor(_value, widget.value, (dynamic value) => Tween<double>(begin: value as double)) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final val = _value?.evaluate(animation) ?? widget.value;
    // Format based on integer vs double
    final formattedValue = val.truncateToDouble() == val 
        ? val.toInt().toString()
        : val.toStringAsFixed(1);
        
    return Text(
      '${widget.prefix}$formattedValue${widget.suffix}',
      style: widget.style,
    );
  }
}
