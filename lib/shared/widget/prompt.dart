import 'dart:async';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

/// Pops the dialog that [context] belongs to, ignoring repeated calls.
///
/// A dialog that is already leaving—like when a double tap fires its button
/// twice—is no longer the navigator's current route, so a further call does
/// nothing, not even to the route below. Returns whether the dialog was still
/// open and has been popped.
bool popDialog<T>(BuildContext context, [T? result]) {
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.of(context).pop(result);
    return true;
  }
  return false;
}

/// One selectable row of a [showPickerDialog].
class PickerOption<T> {
  const PickerOption({required this.value, required this.label, this.trailing});

  final T value;
  final String label;

  /// Replaces the check mark that [showPickerDialog] draws for the
  /// selected option, e.g. a color swatch or an icon preview.
  final Widget? trailing;
}

/// A simple dialog that lets the user pick one of [options].
///
/// The chosen value is returned once the dialog has closed, or null when it
/// was dismissed. [selected] marks the current choice with a check mark
/// and the list opens scrolled to it, so a reader picking from a long
/// list starts at their own choice; pass null when the options carry
/// their own state instead.
Future<T?> showPickerDialog<T>({
  required BuildContext context,
  required String title,
  required List<PickerOption<T>> options,
  T? selected,
  String? note,

  /// Called with the picked value once the dialog has closed. Prefer this
  /// over awaiting the returned future when null is a legitimate value,
  /// because a dismissed dialog is indistinguishable from a null pick.
  ValueChanged<T>? onSelected,
}) {
  final selectedKey = GlobalKey();
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(note, style: Theme.of(context).textTheme.bodySmall),
          ),
        _ScrollToSelection(
          selectedKey: selectedKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in options)
                  ListTile(
                    key: option.value == selected ? selectedKey : null,
                    title: Text(option.label),
                    trailing:
                        option.trailing ??
                        (option.value == selected
                            ? const Icon(Icons.check)
                            : null),
                    onTap: () {
                      if (popDialog(context, option.value)) {
                        onSelected?.call(option.value);
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Scrolls its child's selected tile into view once the dialog is on
/// the screen.
///
/// A dialog's list starts at its first option; a reader picking from
/// a long list starts at their own choice instead.
class _ScrollToSelection extends StatefulWidget {
  const _ScrollToSelection({required this.selectedKey, required this.child});

  final GlobalKey selectedKey;
  final Widget child;

  @override
  State<_ScrollToSelection> createState() => _ScrollToSelectionState();
}

class _ScrollToSelectionState extends State<_ScrollToSelection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = widget.selectedKey.currentContext;
      if (context != null && mounted) {
        Scrollable.ensureVisible(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

abstract class _PromptActionRoute {
  /// Whether the dialog is open.
  bool get isOpen;

  /// Close the dialog. Idempotent.
  void close();
}

class _PromptActionDialog extends _PromptActionRoute {
  _PromptActionDialog(this.route);

  final Route route;

  @override
  bool get isOpen => route.isActive;

  @override
  void close() {
    NavigatorState? navigator = route.navigator;
    if (route.isActive) {
      if (navigator != null) {
        if (route.isCurrent) {
          navigator.pop();
        } else {
          navigator.removeRoute(route);
        }
      }
    }
  }
}

class _PromptActionSheet extends _PromptActionRoute {
  _PromptActionSheet(this.controller) {
    controller.closed.then((_) => _completed = true);
  }

  final PersistentBottomSheetController controller;
  bool _completed = false;

  @override
  bool get isOpen => !_completed;

  @override
  void close() => controller.close();
}

class PromptActionController extends ActionController {
  _PromptActionRoute? _route;

  bool get isShown => _route != null && _route!.isOpen;

  @override
  @protected
  void onForgive() => close();

  @override
  @protected
  void onSuccess() => close();

  @override
  void setAction(ActionControllerCallback submit) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      super.setAction(submit);
    });
  }

  FutureOr<void> showOrAction(BuildContext context, Widget child) async {
    if (action != null) {
      action!();
    } else {
      await show(context, child);
    }
  }

  FutureOr<void> showAndAction(
    BuildContext context,
    ActionControllerCallback submit,
  ) async {
    super.setAction(submit);
    action!();
    await show(context, null);
  }

  Widget build(BuildContext context, Widget? child) => PromptActions(
    controller: this,
    child: ActionIndicators(controller: this, child: child),
  );

  FutureOr<void> show(BuildContext context, Widget? child) {
    if (Theme.of(context).isDesktop) {
      return showDialog(
        context: context,
        builder: (context) {
          _route = _PromptActionDialog(ModalRoute.of(context)!);
          return AlertDialog(
            content: SizedBox(width: 600, child: build(context, child)),
          );
        },
      ).then((_) => close());
    } else {
      final sheetController = Scaffold.of(
        context,
      ).showBottomSheet((context) => build(context, child));
      _route = _PromptActionSheet(sheetController);
      return sheetController.closed.then((_) => close());
    }
  }

  void close() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _route?.close();
      reset();
    });
  }
}

class LoadingDialogActionController extends PromptActionController {
  @override
  FutureOr<void> show(BuildContext context, [Widget? child]) => super.show(
    context,
    ListenableBuilder(
      listenable: this,
      builder: (context, child) => PopScope(
        canPop: !isLoading,
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return Text(AppLocalizations.of(context).loading);
            } else if (isError) {
              return Text(error!.message);
            } else {
              return const SizedBox();
            }
          },
        ),
      ),
    ),
  );
}

class _PromptActions extends InheritedNotifier<PromptActionController> {
  const _PromptActions({required super.child, required this.controller})
    : super(notifier: controller);

  final PromptActionController controller;
}

class PromptActions extends StatelessWidget {
  const PromptActions({super.key, required this.child, this.controller});

  final Widget child;
  final PromptActionController? controller;

  static PromptActionController of(BuildContext context) => maybeOf(context)!;

  static PromptActionController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PromptActions>()?.controller;

  @override
  Widget build(BuildContext context) {
    return SubDefault<PromptActionController?>(
      value: controller,
      create: () => PromptActionController(),
      dispose: (value) => value?.dispose(),
      keys: [controller, Theme.of(context).isDesktop],
      builder: (context, controller) => _PromptActions(
        controller: this.controller ?? controller!,
        child: child,
      ),
    );
  }
}

class ActionIndicators extends StatelessWidget {
  const ActionIndicators({
    super.key,
    required this.controller,
    required this.child,
  });

  final ActionController controller;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSize(
            duration: defaultAnimationDuration,
            child: AnimatedSwitcher(
              duration: defaultAnimationDuration,
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: controller.isError && !controller.isForgiven
                  ? Padding(
                      key: ValueKey(controller.error),
                      padding: const EdgeInsets.only(right: 10),
                      child: Icon(
                        Icons.warning_amber,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : controller.isLoading
                  ? const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: HexagonalLoadingIndicator(size: 24),
                    )
                  : const SizedBox(),
            ),
          ),
          if (child != null) Expanded(child: child),
        ],
      ),
    );
  }
}

class PromptFab extends StatelessWidget {
  const PromptFab({
    super.key,
    this.controller,
    required this.builder,
    required this.icon,
    this.confirmIcon,
  });

  final Widget icon;
  final Widget? confirmIcon;
  final PromptActionController? controller;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    PromptActionController controller =
        this.controller ?? PromptActions.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return FloatingActionButton(
          onPressed: controller.isLoading
              ? null
              : () => controller.showOrAction(context, builder(context)),
          child: controller.isShown
              ? (confirmIcon ?? const Icon(Icons.check))
              : icon,
        );
      },
    );
  }
}

class PromptTextFieldSuffix extends StatelessWidget {
  const PromptTextFieldSuffix({super.key, this.icon, this.controller});

  final Widget? icon;
  final PromptActionController? controller;

  @override
  Widget build(BuildContext context) {
    PromptActionController controller =
        this.controller ?? PromptActions.of(context);
    bool hasFab = Scaffold.maybeOf(context)?.hasFloatingActionButton ?? false;
    if (hasFab || !controller.isShown) {
      return const SizedBox();
    } else {
      return IconButton(
        icon: icon ?? const Icon(Icons.check),
        tooltip: AppLocalizations.of(context).actionOk,
        onPressed: controller.isLoading ? null : controller.action,
      );
    }
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Theme.of(context).iconTheme.color!,
          ),
          height: 3,
          width: 32,
        ),
      ],
    );
  }
}

const double promptSheetRest = 0.6;

/// Shows [sliver] under [header], as a dialog on desktop and a sheet
/// elsewhere.
///
/// Both sides scroll the content themselves, so the caller passes plain
/// slivers.
///
/// [pinnedHeader] holds the header while the content scrolls under it, and the
/// sheet's grab handle stays pinned either way.
Future<T?> showSliverPrompt<T>(
  BuildContext context, {
  required WidgetBuilder header,
  required Widget sliver,
  bool pinnedHeader = true,
  double dialogWidth = 600,
  Widget Function(BuildContext context, Widget child)? parentBuilder,
  BoxConstraints? dialogConstraints,
}) {
  final Widget headerSliver = SliverToBoxAdapter(
    child: Builder(builder: header),
  );
  final List<Widget> slivers = [if (!pinnedHeader) headerSliver, sliver];

  if (Theme.of(context).isDesktop) {
    Widget content = CustomScrollView(shrinkWrap: true, slivers: slivers);
    if (dialogConstraints != null) {
      content = ConstrainedBox(constraints: dialogConstraints, child: content);
    }
    return showDialog<T>(
      context: context,
      builder: (context) {
        final Widget dialog = AlertDialog(
          titlePadding: EdgeInsets.zero,
          contentPadding: EdgeInsets.zero,
          title: pinnedHeader
              ? SizedBox(
                  width: dialogWidth,
                  child: Builder(builder: header),
                )
              : null,
          content: SizedBox(width: dialogWidth, child: content),
        );
        return parentBuilder?.call(context, dialog) ?? dialog;
      },
    );
  }
  return showAppSheet<T>(
    context,
    initialOffset: const SheetOffset.proportionalToViewport(promptSheetRest),
    snapGrid: const SheetSnapGrid(
      snaps: [
        SheetOffset.proportionalToViewport(promptSheetRest),
        SheetOffset(1),
      ],
    ),
    builder: (context) {
      final Widget sheet = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          if (pinnedHeader) Builder(builder: header),
          Expanded(child: CustomScrollView(primary: true, slivers: slivers)),
        ],
      );
      return parentBuilder?.call(context, sheet) ?? sheet;
    },
  );
}

/// Shows a box [body] under [header], as a dialog on desktop and a sheet
/// elsewhere.
Future<T?> showPrompt<T>(
  BuildContext context, {
  required WidgetBuilder header,
  required Widget body,
  bool pinnedHeader = false,
  double dialogWidth = 600,
  Widget Function(BuildContext context, Widget child)? parentBuilder,
  BoxConstraints? dialogConstraints,
}) => showSliverPrompt<T>(
  context,
  header: header,
  sliver: SliverToBoxAdapter(child: body),
  pinnedHeader: pinnedHeader,
  dialogWidth: dialogWidth,
  parentBuilder: parentBuilder,
  dialogConstraints: dialogConstraints,
);

class PromptHeader extends StatelessWidget {
  const PromptHeader({super.key, required this.title, required this.actions});

  final Widget title;
  final Widget actions;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    vertical: 12,
    horizontal: 16,
  );

  @override
  Widget build(BuildContext context) {
    const Widget divider = Divider(indent: 4, endIndent: 4);
    if (Theme.of(context).isDesktop) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: padding,
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowSpacing: 8,
              children: [title, actions],
            ),
          ),
          divider,
        ],
      );
    }
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, divider, actions],
      ),
    );
  }
}
