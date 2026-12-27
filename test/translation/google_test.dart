import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseGoogleResponse', () {
    test('joins the translated segments', () {
      expect(
        parseGoogleResponse([
          [
            ['你好', 'hello'],
            ['世界', 'world'],
          ],
        ]),
        '你好世界',
      );
    });

    test('returns null for an empty payload', () {
      expect(parseGoogleResponse(<dynamic>[]), isNull);
    });
  });

  group('GoogleTranslationService', () {
    test('exposes its batching limits', () {
      final service = GoogleTranslationService();
      expect(service.id, 'google');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 4000);
    });

    test('pins the simplified script for a bare zh target', () {
      // A bare zh left the script to the server's own default, which
      // answered traditional chinese to simplified readers.
      expect(googleEngineLanguage('zh'), 'zh-CN');
      expect(googleEngineLanguage('zh_Hant'), 'zh-TW');
      expect(googleEngineLanguage('en'), 'en');
      expect(googleEngineLanguage('pt_BR'), 'pt-BR');
    });
  });

  group('GoogleTranslationService multi-text requests', () {
    test(
      'translates multiple texts individually on translate_a/single',
      () async {
        final requestedTexts = <String>[];
        final dio = Dio()
          ..httpClientAdapter = _FakeAdapter((options) {
            final data = options.data as Map<String, dynamic>;
            final q = data['q'] as String;
            requestedTexts.add(q);
            return ResponseBody.fromString(
              jsonEncode([
                [
                  ['tr:$q', q],
                ],
                null,
                'en',
                null,
                null,
                null,
                null,
                <dynamic>[],
              ]),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json'],
              },
            );
          });
        final service = GoogleTranslationService(dio: dio);
        final result = await service.translate(
          const TranslationRequest(
            texts: ['hello', 'world'],
            sourceLanguage: 'en',
            targetLanguage: 'zh',
          ),
        );
        expect(requestedTexts, ['hello', 'world']);
        expect(result.texts, ['tr:hello', 'tr:world']);
      },
    );
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _handler(options);
}
