import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'credentials.freezed.dart';

part 'credentials.g.dart';

@freezed
abstract class Credentials with _$Credentials {
  const factory Credentials({
    required String username,
    @JsonKey(name: 'apikey') required String password,
  }) = _Credentials;

  const Credentials._();

  factory Credentials.fromJson(dynamic json) => _$CredentialsFromJson(json);

  String get basicAuth =>
      'Basic ${base64Encode(utf8.encode('$username:$password'))}';
}
