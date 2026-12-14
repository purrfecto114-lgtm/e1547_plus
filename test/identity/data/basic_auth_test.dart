import 'package:e1547/identity/identity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses credentials whose base64 carries a plus', () {
    final header = encodeBasicAuth('user+tag', 'p@ss+word');
    expect(parseBasicAuth(header), ('user+tag', 'p@ss+word'));
  });

  test('plain credentials still round-trip', () {
    expect(parseBasicAuth(encodeBasicAuth('user', 'key')), ('user', 'key'));
  });

  test('an unparsable payload answers null instead of throwing', () {
    // No base64 body at all.
    expect(parseBasicAuth('Basic !!!!'), isNull);
    // A payload the strict decoder rejects (no padding).
    expect(parseBasicAuth('Basic YQ'), isNull);
    expect(parseBasicAuth(null), isNull);
    expect(parseBasicAuth('Bearer something'), isNull);
  });
}
