import 'dart:io';

import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Identity');

class LoginLoadingDialog extends StatefulWidget {
  const LoginLoadingDialog({
    super.key,
    required this.identity,
    required this.host,
    required this.username,
    required this.apikey,
    this.activate = false,
    this.verifier = checkCredentials,
    this.onError,
    this.onDone,
  });

  final Identity? identity;
  final String host;
  final String? username;
  final String? apikey;
  final bool activate;

  /// Verifies the assembled credentials against the host before they are
  /// stored. Injectable so tests can run the dialog without a network.
  final Future<CredentialCheckResult> Function({
    required String host,
    Map<String, String>? headers,
  })
  verifier;

  final ValueSetter<String?>? onError;
  final VoidCallback? onDone;

  @override
  State<LoginLoadingDialog> createState() => _LoginLoadingDialogState();
}

class _LoginLoadingDialogState extends State<LoginLoadingDialog> {
  @override
  void initState() {
    super.initState();
    // Localizations must not be read during initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) login();
    });
  }

  Future<void> login() async {
    // Resolved up front, contexts must not cross async gaps.
    final l10n = AppLocalizations.of(context);
    NavigatorState navigator = Navigator.of(context);
    IdentityClient client = context.read<IdentityClient>();
    Identity? identity = widget.identity;
    String host = widget.host;
    String? username = widget.username;
    String? apikey = widget.apikey;
    Map<String, String>? headers = Map.of(identity?.headers ?? {});
    if (username != null && apikey != null) {
      if (apikey == OmittedPasswordTextInputFormatter.passwordOmitted) {
        apikey = parseBasicAuth(headers[HttpHeaders.authorizationHeader])?.$2;
        if (apikey == null) {
          // The omitted key could not be recovered from the stored
          // headers. Throwing here used to leave the blocking dialog
          // up forever, since login itself is never awaited; failing
          // through the same channel as a rejected check keeps the
          // form usable for a retry.
          _logger.warn('Stored credentials unreadable', {'host': host});
          await navigator.maybePop();
          widget.onError?.call(l10n.identityCredentialsRejected);
          return;
        }
      }
      headers[HttpHeaders.authorizationHeader] = encodeBasicAuth(
        username,
        apikey,
      );
    } else {
      headers.remove(HttpHeaders.authorizationHeader);
    }
    try {
      // Storing credentials the server rejects would show the account as
      // logged in until a favorite, vote or sync exposes the failure, so
      // a non-guest login is verified against its host first. Guests
      // carry nothing to verify. A host that cannot be reached leaves
      // the credentials unverified and the form open for a retry.
      if (username != null && apikey != null) {
        final CredentialCheckResult result = await widget.verifier(
          host: host,
          headers: headers,
        );
        if (!mounted) return;
        switch (result) {
          case CredentialCheckResult.ok:
            break;
          case CredentialCheckResult.rejected:
            await navigator.maybePop();
            widget.onError?.call(l10n.identityCredentialsRejected);
            return;
          case CredentialCheckResult.unavailable:
            await navigator.maybePop();
            widget.onError?.call(l10n.identityVerifyUnreachable);
            return;
        }
      }
      if (identity != null) {
        await client.replace(
          identity.copyWith(host: host, username: username, headers: headers),
        );
      } else {
        Identity created = await client.add(
          IdentityRequest(host: host, username: username, headers: headers),
        );
        if (widget.activate) await client.activate(created.id);
      }
    } on DriftRemoteException catch (e, s) {
      Object error = e.remoteCause;
      String? reason;
      // Duplicate username/host combination
      if (error is SqliteException && error.extendedResultCode == 2067) {
        // Reuse an existing anonymous identity so picking Guest is idempotent.
        if (identity == null && username == null) {
          List<Identity> all;
          try {
            all = await client.page(page: 1, limit: 9999);
          } on Object catch (e, s) {
            // The duplicate lookup failing must not wedge the dialog
            // either; report the failure and let the user retry.
            _logger.error('Identity save failed', {'host': host}, e, s);
            await navigator.maybePop();
            widget.onError?.call(null);
            return;
          }
          Iterable<Identity> matches = all.where(
            (e) =>
                e.username == null &&
                normalizeHostUrl(e.host) == normalizeHostUrl(host),
          );
          if (matches.isNotEmpty) {
            if (widget.activate) await client.activate(matches.first.id);
            await navigator.maybePop();
            widget.onDone?.call();
            return;
          }
        }
        reason = l10n.identityDuplicate;
      } else {
        // Any other database failure loses the login the user just
        // entered; the form reports it without a reason, so the log is
        // the only record of what the database said.
        _logger.error('Identity save failed', {'host': host}, error, s);
      }
      await navigator.maybePop();
      widget.onError?.call(reason);
      return;
    } on Object catch (e, s) {
      // A login that fails any other way must still release the
      // blocking dialog instead of wedging the form forever: the
      // catch above only covers drift's remote wrapper, while the
      // verifier and the credential storage can throw their own.
      _logger.error('Login failed', {'host': host}, e, s);
      await navigator.maybePop();
      widget.onError?.call(null);
      return;
    }
    await navigator.maybePop();
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(4),
              child: SizedBox(
                height: 28,
                width: 28,
                child: HexagonalLoadingIndicator(),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.identityConnecting(
                    linkToDisplay(widget.host),
                    widget.username ?? l10n.identityAnonymous,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
