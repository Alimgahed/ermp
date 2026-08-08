import 'package:flutter/material.dart';

import '../brand.dart';
import '../design_system/enterprise_tokens.dart';

/// Non-blocking micro-loading overlay for enterprise integrations.
///
/// The overlay dims the workspace slightly while keeping the shell responsive.
/// Typical duration: 300–800 ms.
class EnterpriseLoadingOverlay extends StatelessWidget {
  const EnterpriseLoadingOverlay({
    super.key,
    required this.message,
    this.subtitle,
  });

  final String message;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IgnorePointer(
      child: Material(
        color: Colors.black.withValues(alpha: 0.18),
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 72),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: t.surfaceBase,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Brand.teal,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message,
                        style: TextStyle(
                          color: t.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: t.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Runs [action] with a lightweight top overlay; UI remains interactive
/// beneath the dim layer except where [blockInteraction] is true.
Future<T> runWithEnterpriseLoading<T>(
  BuildContext context, {
  required String message,
  String? subtitle,
  bool blockInteraction = true,
  required Future<T> Function() action,
}) async {
  final overlayState = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => blockInteraction
        ? EnterpriseLoadingOverlay(message: message, subtitle: subtitle)
        : Stack(
            children: [
              EnterpriseLoadingOverlay(message: message, subtitle: subtitle),
            ],
          ),
  );
  overlayState.insert(entry);
  try {
    return await action();
  } finally {
    entry.remove();
  }
}
