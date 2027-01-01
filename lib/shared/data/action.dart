import 'dart:async';

import 'package:e1547/logs/logs.dart';
import 'package:flutter/material.dart';

typedef ActionControllerCallback = FutureOr<void> Function();

final Logger _logger = Logger('Shared');

class ActionControllerException implements Exception {
  const ActionControllerException({required this.message});

  final String message;
}

class ActionController extends ChangeNotifier {
  ActionControllerCallback? action;
  ActionControllerException? error;
  bool isLoading = false;
  bool isForgiven = false;
  bool get isError => error != null;
  Duration errorTimeout = const Duration(seconds: 3);
  Timer? errorTimer;
  bool _disposed = false;

  /// Listeners are gone once disposed, and every notification here can
  /// land after that: an action's submit keeps running past a dispose,
  /// and the forgive timer outlives it unless dispose cancels it first.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @mustCallSuper
  @protected
  void forgive() {
    errorTimer?.cancel();
    errorTimer = Timer(errorTimeout, () {
      isForgiven = true;
      _notify();
      // Subclasses hook here to react to the timeout (the prompt
      // controller closes its sheet); skipping the call used to leave
      // the error state cleared but the sheet stuck open forever.
      onForgive();
    });
  }

  @mustCallSuper
  @protected
  void reset() {
    isLoading = false;
    isForgiven = false;
    error = null;
    action = null;
    _notify();
  }

  @mustCallSuper
  @protected
  Future<void> execute(ActionControllerCallback submit) async {
    // A retry inside the forgive window must cancel the pending
    // forgive timer: firing it would close the sheet over a retry
    // still running and drop its result.
    errorTimer?.cancel();
    error = null;
    isForgiven = false;
    isLoading = true;
    _notify();
    try {
      await submit();
      onSuccess();
    } on ActionControllerException catch (e) {
      // The controller's own verdict: the message is shown to the user
      // and the flow goes on from here, so it is a warning, not a crash.
      _logger.warn('Action failed', {'message': e.message});
      error = e;
      forgive();
    } on Object catch (e, s) {
      // Any other exception is a bug in the action; the finally below
      // still clears the loading state before the throw moves on.
      _logger.error('Action crashed', null, e, s);
      rethrow;
    } finally {
      // A non-action exception must still clear the loading state, or
      // the fab stays disabled and the text field stays read-only
      // forever.
      isLoading = false;
      _notify();
    }
  }

  @protected
  void onSuccess() {}

  @protected
  void onForgive() {}

  @mustCallSuper
  void setAction(ActionControllerCallback submit) {
    isLoading = false;
    error = null;
    action = () => execute(submit);
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    errorTimer?.cancel();
    super.dispose();
  }
}
