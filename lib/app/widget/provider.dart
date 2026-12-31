/// This file contains global, app-wide default providers.
///
/// They are not meant for usage further down the tree.
/// Using them in such a manner could cause conflicts,
/// because no two controllers should be attached to global singletons.
library;

import 'dart:async';

import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_sub/flutter_sub.dart';

class IdentityClientProvider
    extends
        SubChangeNotifierProvider3<
          AppStorage,
          Settings,
          ClientFactory,
          IdentityClient
        > {
  IdentityClientProvider({super.child, TransitionBuilder? builder})
    : super(
        create: (context, storage, settings, factory) => IdentityClient(
          database: storage.sqlite,
          onCreate: factory.createDefaultIdentity,
        ),
        builder: (context, child) => Consumer2<IdentityClient, Settings>(
          builder: (context, client, settings, child) => SubListener(
            listenable: client,
            listener: () => settings.identity.value = client.identity.id,
            builder: (context) => SubValue<Future<void>>(
              create: () => client.activate(settings.identity.value),
              keys: [client],
              builder: (context, future) {
                // This layer lives below the app's Localizations scope, so
                // the error text can be resolved up front, before the future
                // completes in a post frame callback.
                final l10n = AppLocalizations.of(context);
                return LoadingLayer(
                  future: future,
                  builder: (context, _) =>
                      builder?.call(context, child) ?? child!,
                  errorToString: (error) => l10n.identityActivateFailed(error),
                );
              },
            ),
          ),
          child: child,
        ),
      );
}

class TraitsClientProvider
    extends
        SubChangeNotifierProvider3<
          AppStorage,
          IdentityClient,
          ClientFactory,
          TraitsClient
        > {
  TraitsClientProvider({super.child, TransitionBuilder? builder})
    : super(
        create: (context, storage, identities, factory) => TraitsClient(
          database: storage.sqlite,
          onCreate: (id) async {
            Identity? identity = await identities.getOrNull(id);
            if (identity == null) return null;
            return factory.createDefaultTraits(identity);
          },
        ),
        builder: (context, child) => Consumer2<TraitsClient, IdentityClient>(
          builder: (context, traits, identities, child) =>
              SubValue<Future<void>>(
                create: () => traits.activate(identities.identity.id),
                keys: [traits, identities, identities.identity],
                builder: (context, future) {
                  // See the identity provider above for why this is safe.
                  final l10n = AppLocalizations.of(context);
                  return LoadingLayer(
                    future: future,
                    builder: (context, _) =>
                        builder?.call(context, child) ?? child!,
                    errorToString: (error) => l10n.traitsActivateFailed(error),
                  );
                },
              ),
          child: child,
        ),
      );
}

class SettingsProvider extends SubProvider<AppStorage, Settings> {
  SettingsProvider({super.child, TransitionBuilder? builder})
    : super(
        create: (context, databases) => Settings(databases.preferences),
        builder: (context, child) => PrivateTextFields(
          child: HandednessScope(
            child: DismissScope(
              enabled: context.watch<Settings>().swipeToClose,
              child: builder?.call(context, child) ?? child!,
            ),
          ),
        ),
      );
}

class ClientFactoryProvider extends SubProvider0<ClientFactory> {
  ClientFactoryProvider({super.child, super.builder})
    : super(create: (context) => ClientFactory());
}

class BiometricsWatcherProvider
    extends SubListenableProvider0<BiometricsWatcher> {
  BiometricsWatcherProvider({super.child, super.builder})
    : super(
        create: (context) => BiometricsWatcher(),
        dispose: (context, watcher) => watcher.dispose(),
      );
}

class ClientProvider
    extends
        SubProvider5<
          AppStorage,
          IdentityClient,
          TraitsClient,
          ClientFactory,
          ProxyConfig?,
          Client
        > {
  ClientProvider({super.child, super.builder})
    : super(
        create: (context, storage, identities, traits, factory, proxy) =>
            factory.create(
              ClientConfig(
                identity: identities.identity,
                traits: traits.notifier,
                storage: storage,
              ),
              // The android system proxy decides the http adapter. It
              // arrives as a provider dependency, so a proxy switched on
              // after boot rebuilds every client onto it instead of
              // needing a restart.
              proxy: proxy,
            ),
        keys: (context) => [
          context.watch<IdentityClient>().identity,
          context.watch<TraitsClient>(), // notifier is created per identity
          context.watch<AppStorage>().queryCache,
        ],
        dispose: (context, client) {
          // A switch disposes the switched-away client, and the
          // cancellations it lands on the client's queries latch as
          // errors in their state. Invalidating keeps their stored
          // pages — an offline reader still gets them — while the
          // error clears, so switching back shows data instead of a
          // failure that never happened.
          final cache = client.storage.queryCache;
          final identity = client.identity.id;
          client.dispose();
          unawaited(
            invalidateIdentityQueries(cache: cache, identity: identity),
          );
        },
      );
}

class FileCacheProvider extends SubProvider<AppStorage, BaseCacheManager> {
  FileCacheProvider({super.child, super.builder})
    : super(
        // The cache hangs off the storage, not the client: it downloads
        // without credentials, so an identity switch has no reason to
        // rebuild it. Under the client it used to be torn down and
        // recreated on every switch — a fresh cronet engine each time —
        // and a switch that disposed the client while the cache's
        // provider was still updating blew up with a
        // ProviderNotFoundException.
        create: (context, storage) {
          final manager = createFileCache(database: storage.sqlite);
          // The budget rides a listenable so the settings retune the
          // running cache without a restart; binding applies the
          // stored value at once, and a smaller budget frees its
          // over-budget tail immediately.
          manager.bindBudget(context.read<Settings>().cacheSize);
          // The video pool's fallback channel. It can only be wired
          // here, where the cache exists and the pool — which sits
          // higher in the tree — is readable: a player whose own
          // transport cannot reach a host asks this channel about the
          // url and plays the media through it when it answers, with
          // the fetched copy landing in the shared cache.
          context.read<VideoService>().mediaFallback = VideoMediaFallback(
            probe: manager.serves,
            download: (url) async => (await manager.getSingleFile(url)).path,
          );
          return manager;
        },
        dispose: (context, manager) => manager.dispose(),
      );
}

class AppInfoClientProvider extends SubProvider<ProxyConfig?, AppInfoClient?> {
  AppInfoClientProvider({super.child, super.builder})
    : super(
        create: (context, proxy) => AppInfoClient(
          queryCache: context.read<AppStorage>().queryCache,
          // The updater talks to github, which some networks only
          // reach through the system proxy; the proxy arrives as a
          // provider dependency so a proxy switched on mid-session
          // rebuilds the updater onto it, like every other client.
          proxy: proxy,
        ),
        dispose: (context, client) => client?.dispose(),
      );
}
