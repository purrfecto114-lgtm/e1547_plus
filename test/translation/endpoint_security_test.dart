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
  });
}
