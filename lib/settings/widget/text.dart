import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PrivateTextFields extends StatelessWidget {
  const PrivateTextFields({super.key, required this.child});

  final Widget child;

  /// Returns whether the text fields should be incognito.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PrivateTextFieldProvider>()
          ?.settings
          .incognitoKeyboard
          .value ??
      false;

  /// Returns whether the incognito mode also forces a password-style
  /// keyboard: the reader asked for the strict mode, and the platform
  /// is the one it helps on. LineageOS's own LatinIME chokes on the
  /// password keyboard, so it stays off by default.
  static bool strictOf(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.android &&
      context
              .dependOnInheritedWidgetOfExactType<_PrivateTextFieldProvider>()
              ?.settings
              .incognitoKeyboardStrict
              .value ==
          true;

  @override
  Widget build(BuildContext context) => _PrivateTextFieldProvider(
    settings: context.watch<Settings>(),
    child: child,
  );
}

class _PrivateTextFieldProvider extends InheritedWidget {
  const _PrivateTextFieldProvider({
    required this.settings,
    required super.child,
  });

  final Settings settings;

  @override
  bool updateShouldNotify(_PrivateTextFieldProvider oldWidget) =>
      settings != oldWidget.settings;
}
