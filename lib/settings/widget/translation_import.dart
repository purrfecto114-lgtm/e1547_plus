import 'dart:convert';
import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Settings');

/// Parses an imported tag description file.
///
/// It reads a flat json object and skips the entries it cannot use, so a
/// file with one bad entry still imports the rest; a broken file
/// imports nothing.
Map<String, String> parseTagDictionary(String json) {
  try {
    final decoded = jsonDecode(json);
    if (decoded is! Map) return {};
    final entries = <String, String>{};
    decoded.forEach((key, value) {
      if (key is String && value is String) entries[key] = value;
    });
    return entries;
  } on Object catch (e) {
    // FormatException covers malformed json; a deeply nested file can
    // instead exhaust the parser's stack, which surfaces as a
    // StackOverflowError and must fail the import just as quietly.
    // Only the error type is logged: a FormatException's text quotes
    // the file's contents.
    _logger.debug('Tag dictionary unparsable', {
      'error': e.runtimeType.toString(),
    });
    return {};
  }
}

/// The screen that imports the user's own tag descriptions.
class TranslationImportPage extends StatelessWidget {
  const TranslationImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.translationImportTitle)),
      body: LimitedWidthLayout.builder(
        builder: (context) => ListView(
          primary: true,
          padding: defaultActionListPadding.add(
            LimitedWidthLayout.of(context).padding,
          ),
          children: [
            Text(l10n.translationImportDescription),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => pickFile(context),
              child: Text(l10n.translationImportButton),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickFile(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final language = dictionaryLanguageOf(
      Localizations.maybeLocaleOf(context) ?? const Locale('en'),
    );
    final database = context.read<AppStorage>().sqlite;
    // iOS needs custom file type declarations but we are lazy so we pick any
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      dialogTitle: l10n.translationImportTitle,
      type: Platform.isIOS ? FileType.any : FileType.custom,
      allowedExtensions: Platform.isIOS ? null : ['json'],
      withData: true,
    );
    final bytes = result?.files.single.bytes;
    if (bytes == null) return;
    // The file is buffered whole before it is parsed; a bound keeps a
    // mistakenly picked huge file from parking itself in memory. 8 MiB
    // holds every realistic dictionary with orders of room to spare.
    const maxDictionaryBytes = 8 * 1024 * 1024;
    if (bytes.length > maxDictionaryBytes) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.translationImportTooLarge)),
      );
      return;
    }
    final Map<String, String> entries;
    try {
      entries = parseTagDictionary(utf8.decode(bytes));
    } on Object catch (e, s) {
      // A file that is not utf8 holds nothing readable either; the
      // reader sees the same verdict a json file without entries gets.
      _logger.warn('Tag dictionary import failed', null, e, s);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.translationImportEmpty)),
      );
      return;
    }
    if (entries.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.translationImportEmpty)),
      );
      return;
    }
    try {
      await TagDictionaryRepository(
        database: database,
      ).putAll(language, entries);
    } on Object catch (e, s) {
      // The file was fine and the write failed: the reader must not
      // take the silence for a completed import.
      _logger.warn('Tag dictionary import failed', null, e, s);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.databaseImportFailed(e.toString()))),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.translationImportDone(entries.length))),
    );
  }
}
