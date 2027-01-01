import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildTranslationPrompt', () {
    test('names the target language and lists the texts', () {
      final prompt = buildTranslationPrompt([
        'one first text',
        'two second text',
      ], 'zh');
      expect(prompt, contains('zh'));
      expect(prompt, contains('one first text'));
      expect(prompt, contains('two second text'));
    });
  });

  group('OpenAiCompatibleService', () {
    test('exposes its batching limits', () {
      final service = OpenAiCompatibleService(
        endpoint: 'http://localhost:11434/v1/chat/completions',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(service.id, 'openai-compatible');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 8000);
    });

    Future<List<Object?>> authorizationFor(String apiKey) async {
      final adapter = _HeaderAdapter();
      final service = OpenAiCompatibleService(
        endpoint: 'http://localhost:11434/v1/chat/completions',
        model: 'llama3',
        apiKey: apiKey,
        dio: Dio()..httpClientAdapter = adapter,
      );
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(anything),
      );
      return adapter.authorization;
    }

    test('sends no authorization header without a key', () async {
      // The key is optional for a local engine, and a bare "Bearer "
      // is a malformed credential rather than an anonymous request.
      expect(await authorizationFor('  '), [null]);
    });

    test('sends the key as a bearer header', () async {
      expect(await authorizationFor(' key '), ['Bearer key']);
    });
  });
}

/// Notes the Authorization header each request carried and refuses it.
class _HeaderAdapter implements HttpClientAdapter {
  final List<Object?> authorization = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    authorization.add(options.headers['Authorization']);
    return ResponseBody.fromString(
      '{"error":"refused"}',
      500,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
