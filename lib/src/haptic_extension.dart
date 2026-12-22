import 'package:flutter/services.dart';

/// Lightweight wrapper around [HapticFeedback] for common tactile cues.
abstract final class KartalHaptic {
  /// Triggers a light impact haptic feedback.
  static Future<void> light() => HapticFeedback.lightImpact();

  /// Triggers a medium impact haptic feedback.
  static Future<void> medium() => HapticFeedback.mediumImpact();

  /// Triggers a selection click haptic feedback.
  static Future<void> selection() => HapticFeedback.selectionClick();

  /// Triggers a standard vibration.
  static Future<void> vibrate() => HapticFeedback.vibrate();
}

/// Provides clipboard helpers on [String].
extension ClipboardStringExtension on String {
  /// Copies this string to the system clipboard.
  Future<void> copyToClipboard() =>
      Clipboard.setData(ClipboardData(text: this));
}
