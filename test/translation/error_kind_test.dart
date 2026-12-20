import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every text with a chosen failure, recording each request it
/// was asked.
class _FailingService implements TranslationService {
  _FailingService(this.failure);

  final TranslationException Function() failure;

  final List<TranslationRequest> requests = [];

  @override
  String get id => 'failing';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    requests.add(request);
    // The batch fails; the single-text retries that follow succeed.
    if (requests.length == 1) throw failure();
    return TranslationResult(
      texts: [for (final text in request.texts) 'translated:$text'],
    );
  }
}

void main() {
  late AppDatabase sqlite;

  setUp(() => sqlite = AppDatabase(NativeDatabase.memory()));
  tearDown(() => sqlite.close());

  List<String> texts(int count) => [
    for (var i = 0; i < count; i++) 'source text $i',
  ];

  group('failure classification', () {
    test('a timeout is a timeout, not a quota', () {
      final error = TranslationException(
        'endpoint request failed',
        kind: translationFailureKindOf(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.receiveTimeout,
          ),
        ),
      );
      expect(error.kind, TranslationFailureKind.timeout);
      expect(error.exhaustsQuota, isFalse);
    });

    test('a 429 is quota, a 401 is auth', () {
      Response<int> status(int code) => Response(
        requestOptions: RequestOptions(path: '/'),
        statusCode: code,
      );
      expect(
        translationFailureKindOf(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            response: status(429),
          ),
        ),
        TranslationFailureKind.quota,
      );
      expect(
        translationFailureKindOf(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            response: status(401),
          ),
        ),
        TranslationFailureKind.auth,
      );
    });

    test('connection errors are network failures', () {
      expect(
        translationFailureKindOf(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.connectionError,
          ),
        ),
        TranslationFailureKind.network,
      );
    });
  });

  group('TranslationController retry storm', () {
    test('a timed-out batch is not retried text by text', () async {
      final service = _FailingService(
        () => const TranslationException(
          'endpoint request failed: timeout',
          kind: TranslationFailureKind.timeout,
        ),
      );
      final controller = TranslationController(
        service: service,
        repository: TranslationRepository(database: sqlite),
        targetLanguage: 'zh',
      );
      addTearDown(controller.dispose);

      await controller.translateAll(texts(20));

      expect(service.requests, hasLength(1));
      expect(controller.error, contains('timeout'));
    });

    test('an unauthorized batch is not retried text by text', () async {
      final service = _FailingService(
        () => const TranslationException(
          'endpoint request failed: 401',
          kind: TranslationFailureKind.auth,
        ),
      );
      final controller = TranslationController(
        service: service,
        repository: TranslationRepository(database: sqlite),
        targetLanguage: 'zh',
      );
      addTearDown(controller.dispose);

      await controller.translateAll(texts(20));

      expect(service.requests, hasLength(1));
    });

    test('a quota refusal keeps retiring the whole run', () async {
      final service = _FailingService(
        () => const TranslationException(
          'endpoint request failed: 429',
          kind: TranslationFailureKind.quota,
        ),
      );
      final controller = TranslationController(
        service: service,
        repository: TranslationRepository(database: sqlite),
        targetLanguage: 'zh',
      );
      addTearDown(controller.dispose);

      await controller.translateAll(texts(20));

      expect(service.requests, hasLength(1));
      expect(
        controller.errorException,
        isA<TranslationException>().having(
          (e) => e.exhaustsQuota,
          'exhaustsQuota',
          isTrue,
        ),
      );
    });

    test('a shape failure still recovers text by text', () async {
      final service = _FailingService(
        () => const TranslationException(
          'the engine sent a different number of answers',
          kind: TranslationFailureKind.structure,
        ),
      );
      final controller = TranslationController(
        service: service,
        repository: TranslationRepository(database: sqlite),
        targetLanguage: 'zh',
      );
      addTearDown(controller.dispose);

      final sources = texts(3);
      await controller.translateAll(sources);

      // The failed batch, then each text on its own.
      expect(service.requests, hasLength(4));
      expect(
        service.requests.skip(1).map((e) => e.texts),
        everyElement(hasLength(1)),
      );
      for (final text in sources) {
        expect(controller.translated(text), 'translated:$text');
      }
    });
  });
}
