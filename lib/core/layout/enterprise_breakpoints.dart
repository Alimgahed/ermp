import 'package:flutter/widgets.dart';

enum EnterpriseViewport { compact, tablet, desktop, wide, board }

abstract final class EnterpriseBreakpoints {
  static const compact = 900.0;
  static const labeledNavigation = 1200.0;
  static const wide = 1440.0;
  static const board = 1760.0;

  static EnterpriseViewport of(double width) {
    if (width < compact) return EnterpriseViewport.compact;
    if (width < labeledNavigation) return EnterpriseViewport.tablet;
    if (width < wide) return EnterpriseViewport.desktop;
    if (width < board) return EnterpriseViewport.wide;
    return EnterpriseViewport.board;
  }

  static double gutter(double width) => switch (of(width)) {
    EnterpriseViewport.compact => 16,
    EnterpriseViewport.tablet => 24,
    EnterpriseViewport.desktop => 28,
    EnterpriseViewport.wide => 32,
    EnterpriseViewport.board => 40,
  };
}

class EnterpriseCanvas extends StatelessWidget {
  const EnterpriseCanvas({
    super.key,
    required this.child,
    this.maxWidth = 1440,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = EnterpriseBreakpoints.gutter(width);
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 48),
          child: child,
        ),
      ),
    );
  }
}
