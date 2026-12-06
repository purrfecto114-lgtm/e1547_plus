import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/widgets.dart';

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

  @override
  void initState() {
    super.initState();
    final storage = context.read<AppStorage>();
    final settings = context.read<Settings>();
    controller = TranslationController(
      service: TranslationServiceFactory.create(settings),
      repository: TranslationRepository(database: storage.sqlite),
      targetLanguage: _languageOf(settings, context),
    );
    // The settings change from event handlers, so the controller is
    // told outside any build: a notification while a descendant is
    // building is something flutter rejects.
    settings.translationEnabled.addListener(_onEnabled);
    settings.language.addListener(_onLanguage);
    settings.translationService.addListener(_onEngine);
    settings.translationEndpoint.addListener(_onEngine);
    settings.translationModel.addListener(_onEngine);
    settings.translationApiKey.addListener(_onEngine);
    if (settings.translationEnabled.value) {
      controller.enable();
    }
  }

  static String _languageOf(Settings settings, BuildContext context) {
    final stored = settings.language.value;
    final resolved = Localizations.maybeLocaleOf(context)?.languageCode;
    return stored ?? resolved ?? 'en';
  }

  void _onEnabled() {
    if (context.read<Settings>().translationEnabled.value) {
      controller.enable();
    } else {
      controller.disable();
    }
  }

  void _onLanguage() {
    final settings = context.read<Settings>();
    controller.setTargetLanguage(_languageOf(settings, context));
  }

  void _onEngine() {
    controller.setService(
      TranslationServiceFactory.create(context.read<Settings>()),
    );
  }

  @override
  void dispose() {
    final settings = context.read<Settings>();
    settings.translationEnabled.removeListener(_onEnabled);
    settings.language.removeListener(_onLanguage);
    settings.translationService.removeListener(_onEngine);
    settings.translationEndpoint.removeListener(_onEngine);
    settings.translationModel.removeListener(_onEngine);
    settings.translationApiKey.removeListener(_onEngine);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TranslationScope(controller: controller, child: widget.child);
}
