import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/foundation.dart';

/// Whether the running check was asked for explicitly — the about
/// page's pull-to-refresh or its version tile tap. Debug builds skip
/// the passive entry check so development stays free of update
/// prompts, but an explicit ask must reach the network: a completed
/// header over a check that never left the device reads as a check.
final ValueNotifier<bool> explicitVersionCheck = ValueNotifier<bool>(false);

extension AppInfoQuerying on AppInfoClient {
  static const queryKey = 'appInfo';

  Query<List<AppVersion>> useNewVersions({bool beta = false}) => Query(
    cache: queryCache,
    key: [queryKey, 'versions', beta],
    queryFn: () =>
        getNewVersions(beta: beta, force: explicitVersionCheck.value),
  );

  Query<List<Donor>> useBundledDonors() => Query(
    cache: queryCache,
    key: [queryKey, 'donors', 'bundled'],
    queryFn: getBundledDonors,
  );

  Query<List<Donor>> useDonors() =>
      Query(cache: queryCache, key: [queryKey, 'donors'], queryFn: getDonors);
}
