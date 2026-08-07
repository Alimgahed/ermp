import 'package:ermp/core/brand.dart';

import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';

/// Centralizes all demo simulation delays and global UI loading states.
class SimulationEngine {
  /// Simulates a standard enterprise network request.
  static Future<void> simulateNetworkRequest() =>
      Future.delayed(const Duration(milliseconds: 800));

  static Future<void> simulate({
    String? actionName,
    int minSeconds = 1,
    int maxSeconds = 2,
    void Function()? computation,
  }) async {
    await Future.delayed(Duration(seconds: minSeconds));
    if (computation != null) {
      computation();
    }
  }

  /// Simulates an AI processing operation (e.g., parsing CVs).
  static Future<void> simulateAiProcessing({
    String? taskName,
    void Function()? computation,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (computation != null) {
      computation();
    }
  }

  /// Simulates a complex integration (e.g., creating a MS Teams meeting).
  static Future<void> simulateIntegration({
    String? integrationName,
    String? action,
    void Function()? computation,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (computation != null) {
      computation();
    }
  }

  /// Shows a centralized full-screen loading overlay.
  /// Usage:
  /// ```dart
  /// await SimulationEngine.runWithOverlay(context, 'Parsing CVs...', () async {
  ///   await SimulationEngine.simulateAiProcessing();
  /// });
  /// ```
  static Future<T> runWithOverlay<T>(
    BuildContext context,
    String message,
    Future<T> Function() action,
  ) async {
    final overlayState = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => _SimulationOverlay(message: message),
    );

    overlayState.insert(entry);
    try {
      return await action();
    } finally {
      entry.remove();
    }
  }
}

class _SimulationOverlay extends StatelessWidget {
  const _SimulationOverlay({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: t.surfaceBase,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Brand.teal),
              const SizedBox(height: 24),
              Text(
                message,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tx(context, 'Enterprise Simulation Engine', 'محرك المحاكاة المؤسسي'),
                style: TextStyle(
                  color: t.textTertiary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
