import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// The 18+ confirmation shown before a new identity is created.
///
/// Deliberately conversational: the buttons read like a person, not a
/// legal disclaimer. Denial simply returns, no shame.
Future<bool> showAdultGate(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: AlertDialog(
        title: Text(AppLocalizations.of(context).adultGateTitle),
        content: Text(AppLocalizations.of(context).adultGateBody),
        actions: [
          TextButton(
            onPressed: () => popDialog(context, false),
            child: Text(AppLocalizations.of(context).adultGateDeny),
          ),
          TextButton(
            onPressed: () => popDialog(context, true),
            child: Text(AppLocalizations.of(context).adultGateConfirm),
          ),
        ],
      ),
    ),
  ),
).then((value) => value ?? false);

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    this.identity,
    this.initialHost,
    this.onSubmitted,
    this.verifier = checkCredentials,
    this.confirmGate = true,
  });

  final Identity? identity;
  final String? initialHost;
  final VoidCallback? onSubmitted;

  /// Verifies the assembled credentials against the host before they are
  /// stored. Injectable so tests can run the login without a network,
  /// mirroring [LoginLoadingDialog].
  final Future<CredentialCheckResult> Function({
    required String host,
    Map<String, String>? headers,
  })
  verifier;

  /// Whether creating an identity asks for the age confirmation here.
  ///
  /// The onboarding carries its own age confirmation page right before
  /// the login step, so its login form runs with this off to keep from
  /// asking twice; every other path — the identity page, and tests —
  /// keeps the dialog.
  final bool confirmGate;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController hostController = TextEditingController(
    text: widget.identity?.host ?? widget.initialHost,
  );
  late final TextEditingController usernameController = TextEditingController(
    text: widget.identity?.username,
  );
  late final TextEditingController apikeyController = TextEditingController(
    text: widget.identity?.headers?[HttpHeaders.authorizationHeader] != null
        ? OmittedPasswordTextInputFormatter.passwordOmitted
        : null,
  );

  late bool? withAuth = isEditing ? widget.identity!.username != null : null;
  String? error;

  bool get isEditing => widget.identity != null;

  bool get isFulfilled {
    if (isEditing) return true;
    switch (withAuth) {
      case null:
        return false;
      case false:
        return true;
      case true:
        return usernameController.text.trim().isNotEmpty &&
            apikeyController.text.trim().isNotEmpty;
    }
  }

  @override
  void dispose() {
    hostController.dispose();
    usernameController.dispose();
    apikeyController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    if (withAuth == null) return;
    // A double tap would stack a second loading dialog on the first one.
    if (ModalRoute.of(context)?.isCurrent == false) return;
    // A plaintext host sends the basic auth header (and any cookie the
    // login earns) in the clear. Desktop platforms allow it while the
    // mobile ones block cleartext outright, so the credentials would
    // cross the network readable by anyone on the path. Ask before
    // that happens; a guest identity keeps the old silent behaviour.
    final host = hostController.text.trim();
    final carriesCredentials =
        withAuth == true &&
        usernameController.text.trim().isNotEmpty &&
        apikeyController.text.trim().isNotEmpty;
    if (host.startsWith('http://') && carriesCredentials) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context).identityInsecureHostTitle),
          content: Text(
            AppLocalizations.of(context).identityInsecureHostBody,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context).actionCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppLocalizations.of(context).actionContinue),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
    }
    // e621 is an adults-only community: every new identity — logged in
    // or guest — confirms the age gate before it is created, unless the
    // surrounding flow (the onboarding's own age page) already did.
    // Editing an existing identity has already passed the gate once.
    if (!isEditing && widget.confirmGate) {
      final confirmed = await showAdultGate(context);
      if (!confirmed || !mounted) return;
      // The dialog could have been dismissed by navigation meanwhile.
      if (ModalRoute.of(context)?.isCurrent == false) return;
    }
    // Resolved up front, contexts must not cross async gaps.
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => LoginLoadingDialog(
        identity: widget.identity,
        host: hostController.text,
        username: withAuth! ? usernameController.text : null,
        apikey: withAuth! ? apikeyController.text : null,
        activate: !isEditing,
        verifier: widget.verifier,
        onError: (value) => setState(() {
          String reason = value ?? l10n.identityLoginCheckDetails;
          error = l10n.identityLoginFailed(reason);
        }),
        onDone: widget.onSubmitted,
      ),
    );
  }

  Widget apiKeyLink() {
    return ListenableBuilder(
      listenable: hostController,
      builder: (context, _) {
        ClientFactory factory = context.watch<ClientFactory>();
        String? apiKeysUrl = factory.apiKeysUrl(hostController.text);
        String? registrationUrl = factory.registrationUrl(hostController.text);
        if (apiKeysUrl != null) {
          return Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launch(apiKeysUrl),
              child: Text(AppLocalizations.of(context).identityApikeyHelp),
            ),
          );
        }
        if (registrationUrl != null) {
          return Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launch(registrationUrl),
              child: Text(AppLocalizations.of(context).identitySignupPrompt),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HostFormField(controller: hostController, readOnly: isEditing),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              AppLocalizations.of(context).identityHostHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
          _AuthModeSelector(
            withAuth: withAuth,
            onChanged: (value) => setState(() {
              withAuth = value;
              error = null;
            }),
          ),
          AnimatedSize(
            duration: defaultAnimationDuration,
            alignment: Alignment.topCenter,
            child: withAuth == true
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      UsernameFormField(controller: usernameController),
                      ApikeyFormField(
                        controller: apikeyController,
                        canOmit: isEditing,
                      ),
                      apiKeyLink(),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          IgnorePointer(
            ignoring: withAuth == null,
            child: ExcludeSemantics(
              excluding: withAuth == null,
              child: AnimatedOpacity(
                opacity: withAuth == null ? 0 : 1,
                duration: defaultAnimationDuration,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        usernameController,
                        apikeyController,
                      ]),
                      builder: (context, _) {
                        final l10n = AppLocalizations.of(context);
                        Widget child = Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isEditing
                                    ? l10n.actionSave
                                    : (withAuth == true
                                          ? l10n.identityLogin
                                          : l10n.identityBrowseAnonymously),
                              ),
                              if (!isEditing) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, size: 18),
                              ],
                            ],
                          ),
                        );
                        return isFulfilled
                            ? ElevatedButton(onPressed: submit, child: child)
                            : OutlinedButton(onPressed: submit, child: child);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthModeSelector extends StatelessWidget {
  const _AuthModeSelector({required this.withAuth, required this.onChanged});

  final bool? withAuth;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    ColorScheme scheme = Theme.of(context).colorScheme;
    ButtonStyle? themeStyle = TextButtonTheme.of(context).style;

    Widget segment(String label, bool selected, VoidCallback onTap) {
      return Expanded(
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: scheme.onSurface,
            backgroundColor: selected
                ? scheme.primary.withValues(alpha: 0.08)
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(
                color: selected ? scheme.primary : Colors.transparent,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
            textStyle: TextStyle(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ).merge(themeStyle),
          child: Text(label),
        ),
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          segment(
            AppLocalizations.of(context).identitySignIn,
            withAuth == true,
            () => onChanged(true),
          ),
          segment(
            AppLocalizations.of(context).identityGuest,
            withAuth == false,
            () => onChanged(false),
          ),
        ],
      ),
    );
  }
}
