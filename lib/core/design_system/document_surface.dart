import 'package:flutter/material.dart';

import '../brand.dart';
import 'enterprise_tokens.dart';

class DocumentSurface extends StatelessWidget {
  const DocumentSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(32),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final paper = context.tokens.documentPaper;
    final ink = context.tokens.documentInk;
    final paperTheme = base.copyWith(
      canvasColor: paper,
      cardColor: paper,
      dividerColor: const Color(0xffcbd6dc),
      extensions: [
        ...base.extensions.values.where(
          (extension) => extension is! EnterpriseTokens,
        ),
        EnterpriseTokens.light.copyWith(documentPaper: paper, documentInk: ink),
      ],
      colorScheme: base.colorScheme.copyWith(
        primary: EnterpriseTokens.light.info,
        onPrimary: Colors.white,
        secondary: EnterpriseTokens.light.success,
        onSecondary: Colors.white,
        surface: paper,
        onSurface: ink,
        outline: const Color(0xffbac8cf),
        outlineVariant: const Color(0xffd8e1e5),
      ),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: Brand.navy),
      primaryTextTheme: base.primaryTextTheme.apply(
        bodyColor: ink,
        displayColor: Brand.navy,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xffcbd6dc)),
      iconTheme: IconThemeData(color: ink),
    );

    return Theme(
      data: paperTheme,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
          border: Border.all(color: const Color(0xffbac8cf)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24081720),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: ink),
          child: IconTheme(
            data: IconThemeData(color: ink),
            child: child,
          ),
        ),
      ),
    );
  }
}
