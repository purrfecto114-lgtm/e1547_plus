import 'dart:async';

import 'package:e1547/account/account.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

final Logger _logger = Logger('Account');

class AccountConnector extends StatelessWidget {
  const AccountConnector({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return AvailabilityCheck(
      // Re-checking with every client switch needs a fresh state;
      // without the key, the old state would keep its checked client
      // and never re-run its check.
      key: ValueKey(client),
      navigatorKey: navigatorKey,
      child: SubEffect(
        effect: () {
          // A failed pull leaves the traits as they are until the
          // next refresh; it must not surface as an unhandled
          // exception at startup.
          unawaited(
            client.accounts.pull().catchError((Object e, StackTrace s) {
              _logger.warn(
                'Account pull failed',
                {'identity': client.identity.id},
                e,
                s,
              );
            }),
          );
          return null;
        },
        keys: [client],
        child: SubValueListener(
          listenable: client.traits,
          listener: (traits) {
            // A push writes its value into the traits itself, optimistically
            // and back again on a rollback; pushing that echo re-applies a
            // value whose push just failed, for as long as the server
            // refuses, so the client's own writes are not answered.
            if (client.accounts.isWriting) return;
            // The pull above swallows its errors by design; the push
            // must too: a rejected or unreachable server would
            // otherwise escape this listener as an unhandled async
            // error with no context, and the optimistic traits would
            // sit unsynced without any trace.
            unawaited(
              client.accounts.push(traits: traits).catchError((
                Object e,
                StackTrace s,
              ) {
                _logger.warn(
                  'Denylist push failed; local edit rolled back',
                  {'entries': traits.denylist.length},
                  e,
                  s,
                );
              }),
            );
          },
          builder: (context, _) => child,
        ),
      ),
    );
  }
}
