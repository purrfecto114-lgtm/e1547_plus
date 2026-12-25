import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('endpoint transport', () {
    test('https is private wherever it points', () {
      expect(
        endpointTransportIsPrivate(Uri.parse('https://example.com/translate')),
        isTrue,
      );
    });

    test('plain http is private on the loopback hosts only', () {
      expect(
        endpointTransportIsPrivate(Uri.parse('http://localhost:5000')),
        isTrue,
      );
      expect(
        endpointTransportIsPrivate(Uri.parse('http://127.0.0.1:5000')),
        isTrue,
      );
      expect(
        endpointTransportIsPrivate(Uri.parse('http://[::1]:5000')),
        isTrue,
      );
    });

    test('plain http on another host is not private', () {
      expect(
        endpointTransportIsPrivate(Uri.parse('http://example.com:5000')),
        isFalse,
      );
      expect(
        endpointTransportIsPrivate(Uri.parse('http://192.168.1.4:11434')),
        isFalse,
      );
    });
  });

  group('endpoint cache keys', () {
    test('the openai-compatible key carries the endpoint path', () {
      final one = OpenAiCompatibleService(
        endpoint: 'http://localhost:11434/v1/chat/completions',
        model: 'llama3',
        apiKey: 'key',
      );
      final two = OpenAiCompatibleService(
        endpoint: 'http://localhost:11434/llm/openai',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(one.cacheKey, isNot(two.cacheKey));
      expect(one.cacheKey, contains('/v1/chat/completions'));
    });

    test('the openai-compatible key keeps query credentials out', () {
      final one = OpenAiCompatibleService(
        endpoint: 'https://example.com/v1/chat?token=secret-token',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(one.cacheKey, isNot(contains('secret-token')));
      expect(one.cacheKey, contains('example.com'));
      expect(one.cacheKey, contains('/v1/chat'));
    });

    test('the libretranslate key carries the endpoint path', () {
      final one = LibreTranslateService(
        endpoint: 'http://localhost:5000/translate',
        apiKey: '',
      );
      final two = LibreTranslateService(
        endpoint: 'http://localhost:5000/v2/translate',
        apiKey: '',
      );
      expect(one.cacheKey, isNot(two.cacheKey));
      expect(one.cacheKey, contains('/translate'));
    });

    test('endpoint cache keys omit credentials and normalize empty path', () {
      final withSecret = LibreTranslateService(
        endpoint: 'https://example.com?api_key=secret',
        apiKey: '',
      );
      final bare = LibreTranslateService(
        endpoint: 'https://example.com/',
        apiKey: '',
      );
      expect(withSecret.cacheKey, bare.cacheKey);
      expect(withSecret.cacheKey, 'libretranslate:example.com/');
      expect(withSecret.cacheKey, isNot(endsWith('?')));

      final openaiSecret = OpenAiCompatibleService(
        endpoint: 'https://example.com/v1/chat?token=secret-token',
        model: 'llama3',
        apiKey: 'key',
      );
      final openaiBare = OpenAiCompatibleService(
        endpoint: 'https://example.com/v1/chat',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(openaiSecret.cacheKey, openaiBare.cacheKey);
      expect(
        openaiSecret.cacheKey,
        'openai-compatible:v3:example.com/v1/chat:llama3',
      );
      expect(openaiSecret.cacheKey, isNot(endsWith('?')));

      // userinfo credentials never reach the key either
      final libreUserinfo = LibreTranslateService(
        endpoint: 'https://user:secret@example.com',
        apiKey: '',
      );
      final libreHost = LibreTranslateService(
        endpoint: 'https://example.com',
        apiKey: '',
      );
      expect(libreUserinfo.cacheKey, libreHost.cacheKey);
      expect(libreUserinfo.cacheKey, isNot(contains('secret')));

      final openaiUserinfo = OpenAiCompatibleService(
        endpoint: 'https://user:secret@example.com/v1/chat',
        model: 'llama3',
        apiKey: 'key',
      );
      final openaiHost = OpenAiCompatibleService(
        endpoint: 'https://example.com/v1/chat',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(openaiUserinfo.cacheKey, openaiHost.cacheKey);
      expect(openaiUserinfo.cacheKey, isNot(contains('secret')));
    });
  });
}
