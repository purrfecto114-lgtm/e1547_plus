import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:meta/meta.dart';

/// Password-based encryption for database exports.
///
/// # Format (version 1)
///
/// ```text
/// offset  size  field
/// 0       8     ASCII magic "E1547ENC"
/// 8       1     format version, currently 0x01
/// 9       16    PBKDF2 salt, random
/// 25      12    AES-GCM nonce, random
/// 37      rest  AES-256-GCM ciphertext, followed by the 16 byte tag
/// ```
///
/// # Design notes
///
/// - AES-256-GCM provides confidentiality *and* integrity: a wrong password
///   or a corrupted file fails the tag check instead of yielding garbage.
/// - The key is derived with PBKDF2-HMAC-SHA256. 600k iterations follow
///   OWASP's current guidance; old files with 150k stay readable because
///   the decrypt side tries the legacy count when the new one fails
///   authentication.
/// - A fresh random salt per export prevents precomputation across files;
///   a fresh random nonce per export prevents nonce reuse within one key.
/// - The magic header lets the import detect encrypted files before sqlite
///   tries to parse them, so the user is asked for the password instead of
///   receiving a misleading "not an e1547 database" error.
const String databaseExportMagic = 'E1547ENC';
const int databaseExportFormatVersion = 1;

const int _saltLength = 16;
const int _nonceLength = 12;
const int _headerLength =
    databaseExportMagic.length + 1 + _saltLength + _nonceLength;
// OWASP's current guidance for PBKDF2-HMAC-SHA256 is 600,000 iterations;
// the previous 150,000 dated from before that bump. Old files stay
// readable: the iteration count is not part of the format, and the
// decrypt side accepts both by trying the legacy count when the current
// one fails authentication. Files written from now on use the new count.
@visibleForTesting
const int kdfIterations = 600000;
const int maxKdfIterations = 2000000;
@visibleForTesting
const int legacyKdfIterations = 150000;

// Platform AES where the OS offers it (Android, iOS, macOS); otherwise a
// fallback that runs the pure-dart cipher on a background isolate. Either
// way the ~5 MiB/s of pure-dart GCM never park themselves on the ui
// isolate, where a 64 MiB export froze the screen for over ten seconds.
final AesGcm _cipher = FlutterAesGcm.with256bits();

/// Whether [bytes] starts with the encrypted database export header.
bool hasDatabaseExportMagic(List<int> bytes) {
  if (bytes.length < databaseExportMagic.length) return false;
  for (int i = 0; i < databaseExportMagic.length; i++) {
    if (bytes[i] != databaseExportMagic.codeUnitAt(i)) return false;
  }
  return true;
}

/// Encrypts [plaintext] with [password] into the version 1 export format.
Future<Uint8List> encryptDatabaseExport(
  Uint8List plaintext,
  String password,
) async {
  final salt = _randomBytes(_saltLength);
  final nonce = _cipher.newNonce();
  final key = await _deriveKey(password, salt);
  final box = await _cipher.encrypt(plaintext, secretKey: key, nonce: nonce);

  final builder = BytesBuilder();
  builder.add(ascii.encode(databaseExportMagic));
  builder.addByte(databaseExportFormatVersion);
  builder.add(salt);
  builder.add(nonce);
  builder.add(box.cipherText);
  builder.add(box.mac.bytes);
  return builder.toBytes();
}

/// Streams [input] through AES-256-GCM into the version 1 export
/// format at [output], never holding the whole file in memory.
///
/// The header, the chunked cipher and the trailing mac all run in one
/// background isolate: the pure-dart GCM moves megabytes a second, and
/// a big export must not freeze the screen it reports on. The bytes on
/// disk are exactly what [encryptDatabaseExport] would have written —
/// the same version 1 layout, the same cipher — so the decryptor reads
/// either.
Future<void> writeEncryptedDatabaseExport({
  required File input,
  required File output,
  required String password,
}) async {
  final salt = _randomBytes(_saltLength);
  final nonce = _randomBytes(_nonceLength);
  final keyBytes = await _deriveKey(password, salt);
  final key = await keyBytes.extract();
  await Isolate.run(() async {
    final header = BytesBuilder();
    header.add(ascii.encode(databaseExportMagic));
    header.addByte(databaseExportFormatVersion);
    header.add(salt);
    header.add(nonce);
    final sink = output.openWrite();
    try {
      sink.add(header.toBytes());
      List<int>? macBytes;
      // The pure-dart engine streams chunk by chunk; the platform engine
      // has no streaming state, and its one-shot buffer is what this
      // whole function exists to keep out of memory.
      final cipher = AesGcm.with256bits();
      await for (final chunk in cipher.encryptStream(
        input.openRead(),
        secretKey: key,
        nonce: nonce,
        onMac: (mac) => macBytes = mac.bytes,
      )) {
        sink.add(chunk);
      }
      final mac = macBytes;
      if (mac == null) {
        throw StateError('the cipher never produced a mac');
      }
      sink.add(mac);
      await sink.flush();
    } finally {
      await sink.close();
    }
  });
}

/// Decrypts an export produced by [encryptDatabaseExport].
///
/// Throws a [FormatException] when the header is not an encrypted database
/// export, and lets the cipher's [SecretBoxAuthenticationError] bubble up
/// when the password is wrong or the file is corrupted.
Future<Uint8List> decryptDatabaseExport(
  Uint8List encrypted,
  String password,
) async {
  final magic = ascii.encode(databaseExportMagic);
  if (encrypted.length < _headerLength || !hasDatabaseExportMagic(encrypted)) {
    throw const FormatException('Not an encrypted database export');
  }
  if (encrypted[magic.length] != databaseExportFormatVersion) {
    throw FormatException(
      'Unsupported export format version ${encrypted[magic.length]}',
    );
  }

  final salt = encrypted.sublist(
    magic.length + 1,
    magic.length + 1 + _saltLength,
  );
  final nonceStart = magic.length + 1 + _saltLength;
  final nonce = encrypted.sublist(nonceStart, nonceStart + _nonceLength);
  final data = encrypted.sublist(_headerLength);
  // The tag is the trailing 16 bytes; the package splits both from the
  // concatenated byte range itself.
  if (data.length < 16) {
    throw const FormatException('Encrypted database export is truncated');
  }
  final cipherText = data.sublist(0, data.length - 16);
  final mac = Mac(data.sublist(data.length - 16));

  // Files written before the iteration bump derived their key with the
  // legacy count; authentication (not the password dialog) tells the
  // two apart, so the current count is tried first and the legacy one
  // only on its failure. A wrong password fails both and surfaces the
  // cipher's own SecretBoxAuthenticationError like it always did.
  try {
    final key = await _deriveKey(password, salt);
    final plain = await _cipher.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: key,
    );
    return Uint8List.fromList(plain);
  } on SecretBoxAuthenticationError {
    final key = await _deriveKey(password, salt, legacyKdfIterations);
    final plain = await _cipher.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: key,
    );
    return Uint8List.fromList(plain);
  }
}

/// Derives the export key on a background isolate: one hundred and
/// fifty thousand PBKDF2 rounds would freeze the ui for close to a
/// second on the phones this fork targets, long enough to look like a
/// hang during export and import alike.
Future<SecretKey> _deriveKey(
  String password,
  List<int> salt, [
  int iterations = kdfIterations,
]) async {
  if (iterations <= 0 || iterations > maxKdfIterations) {
    throw RangeError.range(iterations, 1, maxKdfIterations, 'iterations');
  }
  final bytes = await Isolate.run(() async {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final key = await kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return key.extractBytes();
  });
  return SecretKeyData(bytes);
}

/// Cryptographically secure random bytes for salts.
Uint8List _randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}
