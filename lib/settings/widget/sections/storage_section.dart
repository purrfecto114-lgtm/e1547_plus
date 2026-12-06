import 'package:e1547/files/files.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// The tiles that manage the media the app keeps on disk.
class SettingsStorageSection extends StatelessWidget {
  const SettingsStorageSection({super.key});

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      // stretch keeps the section header pinned to the list edge instead
      // of letting the column center its narrower children.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionStorage,
        ),
        ValueListenableBuilder<CacheSize>(
          valueListenable: settings.cacheSize,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.settingsCacheSize),
            subtitle: Text(cacheSizeTitle(context, value)),
            leading: const Icon(Icons.storage_outlined),
            onTap: () => showPickerDialog<CacheSize>(
              context: context,
              title: l10n.settingsCacheSize,
              selected: value,
              note: l10n.cacheSizeNote,
              options: [
                for (final size in CacheSize.values)
                  PickerOption(
                    value: size,
                    label: cacheSizeTitle(context, size),
                  ),
              ],
              onSelected: (size) => settings.cacheSize.value = size,
            ),
          ),
        ),
        const CacheClearTile(),
      ],
    );
  }
}

String cacheSizeTitle(BuildContext context, CacheSize size) => switch (size) {
  CacheSize.automatic => AppLocalizations.of(context).cacheSizeAutomatic,
  CacheSize.small => AppLocalizations.of(context).cacheSizeSmall,
  CacheSize.medium => AppLocalizations.of(context).cacheSizeMedium,
  CacheSize.large => AppLocalizations.of(context).cacheSizeLarge,
};

/// A tile that names the cache's current size and empties it on request.
///
/// The usage rides the cache's own rows, so the subtitle names what the
/// budget actually holds instead of what the directory happens to take.
class CacheClearTile extends StatefulWidget {
  const CacheClearTile({super.key});

  @override
  State<CacheClearTile> createState() => _CacheClearTileState();
}

class _CacheClearTileState extends State<CacheClearTile> {
  Future<int>? _usage;

  @override
  void initState() {
    super.initState();
    _usage = _readUsage();
  }

  Future<int> _readUsage() async {
    final manager = context.read<BaseCacheManager>();
    final repo = (manager as CacheManager).config.repo;
    if (repo is DriftFileCacheStorage) {
      final objects = await repo.getAllObjects();
      var bytes = 0;
      for (final object in objects) {
        bytes += object.length ?? 0;
      }
      return bytes;
    }
    return 0;
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final manager = context.read<BaseCacheManager>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsClearCache),
        content: Text(l10n.clearCacheBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionClear),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      final freed = await _usage ?? 0;
      await manager.emptyCache();
      if (!mounted) return;
      setState(() => _usage = _readUsage());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cacheCleared(formatBytes(freed)))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<int>(
      future: _usage,
      builder: (context, snapshot) => ListTile(
        title: Text(l10n.settingsClearCache),
        subtitle: snapshot.hasData ? Text(formatBytes(snapshot.data!)) : null,
        leading: const Icon(Icons.cleaning_services_outlined),
        onTap: _clear,
      ),
    );
  }
}

/// Formats a byte count the way the storage tiles name their sizes.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
}
