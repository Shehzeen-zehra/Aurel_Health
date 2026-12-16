import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordService {
  static final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );

  static Future<Map<String, String>> hashPassword(String password) async {
    final random = Random.secure();

    final salt = List<int>.generate(16, (_) => random.nextInt(256));

    final key = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final hash = await key.extractBytes();

    return {
      'passwordHash': base64Encode(hash),
      'passwordSalt': base64Encode(salt),
    };
  }

  static Future<bool> verifyPassword({
    required String password,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    final salt = base64Decode(passwordSalt);
    final expectedHash = base64Decode(passwordHash);

    final key = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final actualHash = await key.extractBytes();

    if (actualHash.length != expectedHash.length) {
      return false;
    }

    var difference = 0;

    for (var i = 0; i < actualHash.length; i++) {
      difference |= actualHash[i] ^ expectedHash[i];
    }

    return difference == 0;
  }
}
