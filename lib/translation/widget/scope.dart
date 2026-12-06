import 'package:e1547/translation/translation.dart';
import 'package:flutter/widgets.dart';

/// Carries the [TranslationController] down the widget tree.
///
/// The scope is an [InheritedNotifier], so the widgets that depend on
/// it are rebuilt when the controller notifies — that is what puts a
/// translation on the screen the moment it arrives. [InheritedNotifier]
/// is abstract, so the scope subclasses it and passes the controller as
/// its notifier.
class TranslationScope extends InheritedNotifier<TranslationController> {
  const TranslationScope({
    super.key,
    required TranslationController controller,
    required super.child,
  }) : super(notifier: controller);

  /// The controller of the nearest scope, or null.
  ///
  /// Registers a dependency, so a translation that arrives rebuilds
  /// the caller; call it from a build method only.
  static TranslationController? watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TranslationScope>()
          ?.notifier;

  /// The controller of the nearest scope, or null.
  ///
  /// Walks the tree without registering a dependency, so it is legal
  /// at any time — from event handlers and lifecycle methods alike.
  static TranslationController? read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<TranslationScope>();
    final widget = element?.widget;
    if (widget is! TranslationScope) return null;
    return widget.notifier;
  }
}
