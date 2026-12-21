import 'dart:async';

import 'package:e1547/translation/translation.dart';
import 'package:flutter/widgets.dart';

/// The page-level translation state of one route.
///
/// It is the page's own switch: a null override follows the global
/// one, a true one translates this page on its own — even while the
/// global switch is off — and a false one shows the original whatever
/// the global switch says. The DTexts of the page consult it before
/// the app-wide controller, so the reader flips one page without
/// touching the rest of the app.
class TranslationPageController extends ChangeNotifier {
  TranslationPageController({required this.controller}) {
    // The global switch turning off retires this page's own
    // translation verdicts — see [_onGlobalDisabled] — and an engine
    // or language change wipes the answers this page holds on its
    // own — see [_onInvalidated].
    controller?.addListener(_onController);
    final global = controller;
    _lease = global == null ? null : TranslationLease(global);
    _globalEnabled = controller?.enabled ?? false;
    _invalidations = controller?.invalidations ?? 0;
  }

  /// The controller announced something: its switch and its
  /// invalidations each get their own answer.
  void _onController() {
    _onGlobalDisabled();
    _onInvalidated();
  }

  /// The app-wide controller, or null when none is mounted above.
  ///
  /// The holder keeps one for the app's whole life, so it is held once
  /// here and never follows a rebuild's widget.
  final TranslationController? controller;

  bool? _override;
  final Set<String> _texts = {};
  late final TranslationLease? _lease;

  /// Whether the global switch was on the last time it was heard.
  bool _globalEnabled = false;

  /// The invalidations the page has already answered.
  int _invalidations = 0;

  /// The parts of the page whose translations are turned off.
  ///
  /// The texts still register and their translations still arrive —
  /// a part switched back on shows what already came back — but the
  /// widgets of a disabled part render the original.
  final Set<TranslationCategory> _disabledCategories = {};

  /// The parts of the page whose translations are turned on over the
  /// settings' own default, beside the page's main switch.
  final Set<TranslationCategory> _enabledCategories = {};

  /// Whether the page shows the translations of [category].
  ///
  /// The page's own verdict for the part wins in both directions: a
  /// part the page turned on translates even while the settings leave
  /// it off, and a part the page turned off stays original whatever
  /// the settings say. A part the page never touched follows the
  /// settings' own default — and behind a forced-on page switch, the
  /// part rides the page's own verdict: the page's reader already
  /// decided this page translates, and the settings' global default
  /// must not reach into a page that answers for itself.
  bool categoryEnabled(TranslationCategory category) {
    // The page's own main switch off covers every part of the page:
    // the reader said this page shows the original, and no part
    // verdict may open a part back up behind it — the menu's part
    // switches read as off with it, so the page and its menu agree.
    // The rest of the rows live in [resolveCategoryVerdict], which
    // every caller here and every table test reads the same.
    final controller = this.controller;
    return resolveCategoryVerdict(
      pageOverride: _override,
      globalEnabled: controller?.enabled ?? false,
      partOverride: _disabledCategories.contains(category)
          ? false
          : _enabledCategories.contains(category)
          ? true
          : null,
      settingsDefault:
          controller != null && controller.categoryEnabledByDefault(category),
    );
  }

  /// Flips the page's own switch for [category] over whatever it
  /// currently shows: a part following the settings' default turns
  /// off for this page, a part this page turned off turns back on.
  void toggleCategory(TranslationCategory category) {
    final wasShown = categoryEnabled(category);
    if (wasShown) {
      _disabledCategories.add(category);
      _enabledCategories.remove(category);
    } else {
      _disabledCategories.remove(category);
      _enabledCategories.add(category);
    }
    notifyListeners();
    // A part turned on while the global switch is off fetches on its
    // own: the part's texts belong to this page, and neither the
    // global switch nor the page's own off state may strand them.
    // A forced-off page stays original — its reader said no.
    if (!wasShown && _override != false) {
      final controller = this.controller;
      if (controller != null && !controller.enabled) {
        unawaited(controller.translateAll(_texts));
      }
    }
  }

  /// Whether this page shows the original whatever the global switch
  /// says.
  bool get forcedOriginal => _override == false;

  /// What this page currently shows: its own override, or the global
  /// switch — plus what it already holds — behind a null one.
  bool get showsTranslations {
    if (_override != null) return _override!;
    final controller = this.controller;
    if (controller == null) return false;
    // Behind no override the button answers the same question the
    // page answers: what the page shows is what the global switch
    // says, so the button says that too. Reading the page's own
    // cached history here named a translation the reader could not
    // see behind a global off, and the first tap spent itself on a
    // forced original nothing showed (issue #41's double-tap switch).
    return controller.enabled;
  }

  /// The global switch turning off retires this page's own translation.
  ///
  /// A page that turned itself on translates on its own — behind the
  /// global switch, invisible to it — and a reader who flips the
  /// global switch off names the whole app: a page stuck in its own
  /// mode kept its translations on screen whatever the settings said
  /// (issue #41: the comments stayed translated after the global
  /// off). The page returns to following the global switch, and its
  /// reader can turn it back on on its own later. A forced original
  /// keeps its verdict — both the page and the switch say original,
  /// and the parts the reader turned off on this page stay off with
  /// it.
  void _onGlobalDisabled() {
    final controller = this.controller;
    if (controller == null) return;
    final enabled = controller.enabled;
    if (!enabled && _globalEnabled) {
      var changed = _enabledCategories.isNotEmpty;
      _enabledCategories.clear();
      if (_override == true) {
        _override = null;
        changed = true;
      }
      if (changed) notifyListeners();
    }
    _globalEnabled = enabled;
  }

  /// An engine or language change wiped the answers this page holds.
  ///
  /// The controller's own refetch only serves the texts registered
  /// with it, and a page that translates on its own keeps its texts
  /// to itself — so the wipe left its page on the originals with its
  /// own switch still on, a state nothing but a page re-toggle would
  /// recover (issue #52). The page runs its own texts through the
  /// new configuration the moment it learns its answers are gone.
  void _onInvalidated() {
    final controller = this.controller;
    if (controller == null) return;
    if (controller.invalidations == _invalidations) return;
    _invalidations = controller.invalidations;
    final bool selfTranslating =
        _override == true || _enabledCategories.isNotEmpty;
    if (selfTranslating && !controller.enabled && _texts.isNotEmpty) {
      unawaited(controller.translateAll(_texts));
    }
  }

  @override
  void dispose() {
    _lease?.release();
    controller?.removeListener(_onController);
    super.dispose();
  }

  /// The toggle button's action.
  ///
  /// The override flips first and the notify leaves before the
  /// engine, so the button answers the tap at once; a forced
  /// translation then runs the page's own texts through the engine,
  /// because the global switch stays off.
  Future<void> toggle() async {
    if (showsTranslations) {
      _override = false;
    } else {
      _override = true;
    }
    notifyListeners();
    final controller = this.controller;
    if (_override == true && controller != null && !controller.enabled) {
      await controller.translateAll(_texts);
    }
  }

  /// Registers the [texts] this page shows.
  ///
  /// The texts join the app-wide controller as well, and a page that
  /// translates on its own runs its late texts through the engine —
  /// the comments that arrive after the toggle, for example — and
  /// waits for them, so a caller that awaits this sees them on the
  /// screen.
  Future<void> addTexts(Iterable<String> texts) async {
    final fresh = <String>[];
    for (final text in texts) {
      if (text.isNotEmpty && _texts.add(text)) fresh.add(text);
    }
    if (fresh.isEmpty) return;
    final controller = this.controller;
    if (controller == null) return;
    // A page that translates on its own runs its texts itself: the
    // global registration would double-send them — once through the
    // coalescing window, once through the page's own run — and the
    // page's reader already decided this page pays its own requests.
    final bool selfTranslating =
        _override == true || _enabledCategories.isNotEmpty;
    if (selfTranslating && !controller.enabled) {
      // The text also joins the controller's own registry: the global
      // switch is off, so the registration sends nothing — but it puts
      // the text where a later engine or language change refetches it.
      // Late texts that answered through this page's own run used to
      // strand on their originals after a wipe: the refetch reached
      // only registered texts, and a page re-toggle runs nothing while
      // the global switch is on.
      unawaited(controller.addTexts(fresh, lease: _lease));
      // The registration rides a widget's build: a synchronous run
      // notifies the scope while the building widget's element is
      // mid-build — an ancestor of the current target, which flutter
      // rejects. The controller defers its own registrations for the
      // same reason; the page's run defers with it, and the returned
      // future still completes when the answers are in.
      final done = Completer<void>();
      scheduleMicrotask(() async {
        try {
          await controller.translateAll(fresh);
        } catch (error, stackTrace) {
          done.completeError(error, stackTrace);
          return;
        }
        done.complete();
      });
      return done.future;
    }
    unawaited(controller.addTexts(fresh, lease: _lease));
  }

  /// Test-only state injection for the verdict table.
  @visibleForTesting
  void debugSetOverride(bool? value) {
    _override = value;
    notifyListeners();
  }

  /// Test-only state injection for the verdict table.
  @visibleForTesting
  void debugSetPart(TranslationCategory category, bool? value) {
    if (value == false) {
      _disabledCategories.add(category);
      _enabledCategories.remove(category);
    } else if (value == true) {
      _enabledCategories.add(category);
      _disabledCategories.remove(category);
    } else {
      _disabledCategories.remove(category);
      _enabledCategories.remove(category);
    }
    notifyListeners();
  }
}

/// The priority table of one page part's translation verdict.
///
/// The rows, in order:
///
/// 1. the page's own main switch off — every part of the page shows
///    the original, whatever the global switch, the part's own
///    verdict or the settings' default says;
/// 2. the part's own off verdict — the original, whatever else says;
/// 3. the part's own on verdict — translated, whatever else says;
/// 4. behind no page override of its own, the global switch off —
///    the original;
/// 5. otherwise the settings' default for the part: a page that
///    answers for itself never consults the global switch, and a page
///    that does not follows the switch before the settings speak.
bool resolveCategoryVerdict({
  required bool? pageOverride,
  required bool globalEnabled,
  required bool? partOverride,
  required bool settingsDefault,
}) {
  if (pageOverride == false) return false;
  if (partOverride == false) return false;
  if (partOverride == true) return true;
  if (pageOverride == null && !globalEnabled) return false;
  return settingsDefault;
}

/// Carries the [TranslationPageController] of one page down its tree.
///
/// The scope is an [InheritedNotifier], so the widgets that depend on
/// it are rebuilt when the page's controller notifies — that is what
/// flips the toggle button the moment it answers a tap.
class TranslationPageScope
    extends InheritedNotifier<TranslationPageController> {
  const TranslationPageScope({
    super.key,
    required TranslationPageController controller,
    required super.child,
  }) : super(notifier: controller);

  /// The controller of the nearest page scope, or null.
  ///
  /// Registers a dependency, so a flip of the page's override rebuilds
  /// the caller; call it from a build method only.
  static TranslationPageController? watch(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TranslationPageScope>()
      ?.notifier;

  /// The controller of the nearest page scope, or null.
  ///
  /// Walks the tree without registering a dependency, so it is legal
  /// at any time — from event handlers and lifecycle methods alike.
  static TranslationPageController? read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<TranslationPageScope>();
    final widget = element?.widget;
    if (widget is! TranslationPageScope) return null;
    return widget.notifier;
  }
}

/// Owns the [TranslationPageController] of one route.
///
/// The provider rides above one detail page's tree, so the page's
/// texts, its toggle button and its DTexts share the same page
/// controller, and routes pushed from the page stay outside it: the
/// comments page a reader opens from here follows the global switch,
/// not this page's own.
class TranslationPageProvider extends StatefulWidget {
  const TranslationPageProvider({
    super.key,
    required this.controller,
    required this.child,
  });

  /// The app-wide controller the page's own one rides on.
  final TranslationController? controller;

  final Widget child;

  @override
  State<TranslationPageProvider> createState() =>
      _TranslationPageProviderState();
}

class _TranslationPageProviderState extends State<TranslationPageProvider> {
  late final TranslationPageController controller;

  @override
  void initState() {
    super.initState();
    controller = TranslationPageController(controller: widget.controller);
  }

  @override
  Widget build(BuildContext context) =>
      TranslationPageScope(controller: controller, child: widget.child);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
