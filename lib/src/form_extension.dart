import 'package:flutter/widgets.dart';

/// Provides convenient form and controller helpers on [TextEditingController].
extension TextEditingControllerExtension on TextEditingController {
  /// The `ext` property provides access to [_TextEditingControllerExtension].
  _TextEditingControllerExtension get ext =>
      _TextEditingControllerExtension(this);
}

final class _TextEditingControllerExtension {
  _TextEditingControllerExtension(this._controller);

  final TextEditingController _controller;

  /// Returns [TextEditingController.text] trimmed of leading and trailing whitespace.
  String get trimmedText => _controller.text.trim();

  /// Returns `true` when [trimmedText] is empty.
  bool get isNullOrEmpty => trimmedText.isEmpty;

  /// Clears the controller and unfocuses the current [FocusScopeNode].
  void clearAndUnfocus(BuildContext context) {
    _controller.clear();
    FocusScope.of(context).unfocus();
  }
}

/// Provides convenient validation helpers on `GlobalKey<FormState>`.
extension FormStateKeyExtension on GlobalKey<FormState> {
  /// The `ext` property provides access to [_FormStateKeyExtension].
  _FormStateKeyExtension get ext => _FormStateKeyExtension(this);
}

final class _FormStateKeyExtension {
  _FormStateKeyExtension(this._key);

  final GlobalKey<FormState> _key;

  /// Validates the form and calls `save()` if validation succeeds.
  bool validateAndSave() {
    final state = _key.currentState;
    if (state == null || !state.validate()) return false;
    state.save();
    return true;
  }
}
