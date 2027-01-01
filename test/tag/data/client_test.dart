import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/client.dart';
import '../../_support/fake_e621.dart';
import '../../_support/fixtures.dart';
import '../../_support/harness.dart';

void main() {
  late FakeE621 fake;
  late TagClient client;

  setUpAll(initializeTestApp);

  setUp(() async {
    fake = await FakeE621.start();
    client = TagClient(dio: dioFor(fake));
  });

  tearDown(() => fake.stop());

  test('maps a recorded tag onto the model', () async {
    final recorded = loadFixtureList('tags.json').first;

    final tag = (await client.page()).first;

    expect(tag.id, recorded['id']);
    expect(tag.name, recorded['name']);
    expect(tag.count, recorded['post_count']);
    expect(tag.category, recorded['category']);
  });

  test('a categorised autocomplete carries the caller cancellation', () async {
    final adapter = _TokenAdapter();
    final token = CancelToken();
    final client = TagClient(dio: Dio()..httpClientAdapter = adapter);

    await client.autocomplete(search: 'tag', category: 0, cancelToken: token);

    // the lookup used the caller's token, so a cancelled search cancels
    // the request instead of leaving it to land on a stale screen
    expect(adapter.tokens, [token]);
  });

  test('resolves an alias to its consequent', () async {
    final recorded = loadFixtureList(
      'tag_aliases.json',
    ).firstWhere((e) => e['status'] != 'deleted');

    final alias = await client.aliases(
      query: {
        'search[antecedent_name]': recorded['antecedent_name']! as String,
      },
    );

    expect(alias, recorded['consequent_name']);
  });

  test('previews the tags an edit would apply', () async {
    final recorded = loadFixtureList('tags.json').first;
    final known = recorded['name']! as String;
    const unknown = 'made_up_tag';

    final previews = await client.preview(tags: '$known $unknown');

    // Every posted name is answered, in the posted order.
    expect(previews.map((e) => e.name), [known, unknown]);

    final preview = previews.first;
    expect(preview.id, recorded['id']);
    expect(preview.category, recorded['category']);
    expect(preview.postCount, recorded['post_count']);

    // A name the server has no record of comes back bare — no id —
    // which the tag editor renders as a new tag instead of failing
    // the whole preview.
    final bare = previews.last;
    expect(bare.id, isNull);
    expect(bare.category, isNull);
    expect(bare.postCount, isNull);
  });
}

/// Records the cancel token each request carried and answers an empty
/// tag page.
class _TokenAdapter implements HttpClientAdapter {
  final List<CancelToken?> tokens = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    tokens.add(options.cancelToken);
    return ResponseBody.fromString(
      '[]',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
