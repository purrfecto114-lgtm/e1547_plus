import 'dart:async';

import 'package:e1547/app/app.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/widgets.dart';

final Logger _logger = Logger('Translation');

/// Holds the [TranslationController] and its scope above the navigator.
///
/// The scope belongs above the navigator, so every route is under it —
/// the comments page included. The database comes from the storage, not
/// from the client: the storage is there from the first frame, while
/// the client only exists once the identity is activated.
class TranslationHolder extends StatefulWidget {
  const TranslationHolder({super.key, required this.child});

  final Widget child;

  @override
  State<TranslationHolder> createState() => _TranslationHolderState();
}

class _TranslationHolderState extends State<TranslationHolder> {
  late final TranslationController controller;
  late final Settings _settings;
  Timer? _engineTimer;

  @override
  void initState() {
    super.initState();
    final storage = context.read<AppStorage>();
    final settings = context.read<Settings>();
    // The settings are held by the state: dispose must take its
    // listeners off without looking anything up on a tree that is
    // already being torn down.
    _settings = settings;
    controller = TranslationController(
      service: TranslationServiceFactory.create(settings),
      repository: TranslationRepository(database: storage.sqlite),
      categoryEnabledByDefault: _categoryDefault,
      // The stored language is known at init; the resolved locale is
      // not. Reading Localizations here would register a dependency
      // before this state is ready, which flutter rejects — the first
      // resolve waits for didChangeDependencies.
      targetLanguage: settings.language.value ?? 'en',
    );
    // The settings change from event handlers, so the controller is
    // told outside any build: a notification while a descendant is
    // building is something flutter rejects.
    settings.translationEnabled.addListener(_onEnabled);
    settings.translationCategoryDescription.addListener(_onCategories);
    settings.translationCategoryComment.addListener(_onCategories);
    settings.translationCategoryLabel.addListener(_onCategories);
    settings.language.addListener(_onLanguage);
    settings.translationService.addListener(_onEngine);
    settings.translationEndpoint.addListener(_onEngine);
    settings.translationModel.addListener(_onEngine);
    settings.translationApiKey.addListener(_onEngine);
    settings.translationContactEmail.addListener(_onEngine);
    settings.translationRegion.addListener(_onEngine);
    if (settings.translationEnabled.value) {
      controller.enable();
    }
    // A cached translation costs one request to refetch; a row nobody
    // has read for a month only costs every database export its place.
    // A prune that fails costs nothing but the rows: the next start
    // asks again, and the failure is worth a line, not an unhandled
    // error on the first frame.
    unawaited(
      controller.repository
          .prune(DateTime.now().subtract(const Duration(days: 30)))
          .catchError((Object error) {
            _logger.debug('Translation cache prune failed', {
              'failure': error.toString(),
            });
          }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs at mount and on every locale change: a null language
    // setting follows the app's resolved locale.
    _syncLanguage();
  }

  /// The language the resolved locale stands for.
  ///
  /// A traditional-chinese system locale resolves to its own bucket,
  /// the same way the app's own ui language and the tag dictionary
  /// split their scripts.
  String _resolvedLanguage() {
    final locale = Localizations.maybeLocaleOf(context);
    if (locale == null) return 'en';
    return locale.scriptCode == 'Hant' ? 'zh_Hant' : locale.languageCode;
  }

  /// Follows the stored language, and the resolved one behind a null
  /// setting.
  void _syncLanguage() {
    controller.setTargetLanguage(
      _settings.language.value ?? _resolvedLanguage(),
    );
  }

  /// The settings' own verdict for a part, which the controller
  /// hands the pages under the global switch.
  bool _categoryDefault(TranslationCategory category) => switch (category) {
    TranslationCategory.description =>
      _settings.translationCategoryDescription.value,
    TranslationCategory.comment => _settings.translationCategoryComment.value,
    TranslationCategory.label => _settings.translationCategoryLabel.value,
  };

  /// A part's default flipped: the pages that follow the global
  /// switch show or hide that part's translations, so the controller
  /// announces the change to its listeners — but the texts stay, and
  /// a page that translates on its own keeps showing its own.
  void _onCategories() => controller.defaultsChanged();

  void _onEnabled() {
    if (_settings.translationEnabled.value) {
      controller.enable();
    } else {
      controller.disable();
    }
  }

  void _onLanguage() => _syncLanguage();

  void _onEngine() {
    // Typing an endpoint fires this per keystroke, and a half-typed
    // endpoint is not an engine worth asking: the rebuild waits for the
    // fields to settle, and an engine equal to the current one never
    // clears the translations.
    _engineTimer?.cancel();
    _engineTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      controller.setService(TranslationServiceFactory.create(_settings));
    });
  }

  @override
  void dispose() {
    _engineTimer?.cancel();
    _settings.translationEnabled.removeListener(_onEnabled);
    _settings.translationCategoryDescription.removeListener(_onCategories);
    _settings.translationCategoryComment.removeListener(_onCategories);
    _settings.translationCategoryLabel.removeListener(_onCategories);
    _settings.language.removeListener(_onLanguage);
    _settings.translationService.removeListener(_onEngine);
    _settings.translationEndpoint.removeListener(_onEngine);
    _settings.translationModel.removeListener(_onEngine);
    _settings.translationApiKey.removeListener(_onEngine);
    _settings.translationContactEmail.removeListener(_onEngine);
    _settings.translationRegion.removeListener(_onEngine);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TranslationScope(controller: controller, child: widget.child);
}
