
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../performance/enterprise_loading.dart';

/// Centralizes enterprise integration timing and non-blocking loading states.
class SimulationEngine {
  static final _random = Random();

  static Duration _microDelay([int minMs = 300, int maxMs = 800]) {
    final span = maxMs - minMs;
    return Duration(milliseconds: minMs + _random.nextInt(span <= 0 ? 1 : span));
  }

  /// Simulates a standard enterprise network request (300–600 ms).
  static Future<void> simulateNetworkRequest() =>
      Future.delayed(_microDelay(300, 600));

  static Future<void> simulate({
    String? actionName,
    int minSeconds = 1,
    int maxSeconds = 2,
    void Function()? computation,
  }) async {
    await Future.delayed(_microDelay(400, 700));
    computation?.call();
  }

  /// Simulates an AI processing operation (e.g., parsing CVs).
  static Future<void> simulateAiProcessing({
    String? taskName,
    void Function()? computation,
  }) async {
    await Future.delayed(_microDelay(500, 800));
    computation?.call();
  }

  /// Simulates a complex integration (e.g., creating a MS Teams meeting).
  static Future<void> simulateIntegration({
    String? integrationName,
    String? action,
    void Function()? computation,
  }) async {
    await Future.delayed(_microDelay(450, 750));
    computation?.call();
  }

  /// Runs [action] with a lightweight, non-blocking micro-loading overlay.
  static Future<T> runWithOverlay<T>(
    BuildContext context,
    String message,
    Future<T> Function() action, {
    String? subtitle,
  }) {
    return runWithEnterpriseLoading(
      context,
      message: message,
      subtitle: subtitle,
      blockInteraction: false,
      action: action,
    );
  }
}
