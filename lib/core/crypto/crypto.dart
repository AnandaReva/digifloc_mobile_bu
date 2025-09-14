// lib/crypto/crypto.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

import 'package:pointycastle/export.dart';

class Crypto {
  // HMAC-SHA256
  static String generateHMAC(String message, String key) {
  final hmacSha256 = Hmac(sha256, utf8.encode(key));
  final digest = hmacSha256.convert(utf8.encode(message));
  return base64.encode(digest.bytes);
}

  // PBKDF2 Password Hashing
  static String? generatePBKDF2(
    String text,
    String salt,
    int length,
    int iterations,
  ) {
    //@hunterrkiller
    if (text.isEmpty || salt.isEmpty) return null;

    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    derivator.init(Pbkdf2Parameters(utf8.encode(salt), iterations, length));
    final key = derivator.process(utf8.encode(text));

    final hashHex = hex.encode(key);
    Logger.debug(
      "CryptoService",
      "PBKDF2 -> text: $text, salt: $salt, iter: $iterations, key: $hashHex",
    );
    return hashHex;
  }

  // AES-256 CBC Encrypt
  static String? encryptAES256(String plainText, String keyHex) {
    try {
      Logger.debug("EncryptAES256", "Text: $plainText");
      Logger.debug("EncryptAES256", "Key: $keyHex");

      final key = Uint8List.fromList(hex.decode(keyHex));
      if (key.length != 32) throw Exception("Key must be 32 bytes for AES-256");

      final padded = _pkcs7Pad(Uint8List.fromList(utf8.encode(plainText)), 16);
      final iv = Uint8List(16); // IV nol

      final cipher = CBCBlockCipher(AESEngine())
        ..init(true, ParametersWithIV(KeyParameter(key), iv));

      final encrypted = _processBlocks(cipher, padded);

      return hex.encode(encrypted);
    } catch (e) {
      Logger.error("EncryptAES256", "Error: $e");
      return null;
    }
  }

  // AES-256 CBC Decrypt
  static String? decryptAES256(String cipherTextHex, String keyHex) {
    try {
      Logger.debug("DecryptAES256", "cipherText: $cipherTextHex");
      Logger.debug("DecryptAES256", "key: $keyHex");

      final key = Uint8List.fromList(hex.decode(keyHex));
      final cipherText = Uint8List.fromList(hex.decode(cipherTextHex));
      final iv = Uint8List(16); // IV nol

      if (key.length != 32) throw Exception("Key must be 32 bytes for AES-256");

      final cipher = CBCBlockCipher(AESEngine())
        ..init(false, ParametersWithIV(KeyParameter(key), iv));

      final decrypted = _processBlocks(cipher, cipherText);
      final unpadded = _pkcs7Unpad(decrypted);

      return utf8.decode(unpadded);
    } catch (e) {
      Logger.error("DecryptAES256", "Error: $e");
      return null;
    }
  }

  // Helpers
  static Uint8List _pkcs7Pad(Uint8List data, int blockSize) {
    final padLen = blockSize - (data.length % blockSize);
    final padded = Uint8List(data.length + padLen)..setAll(0, data);
    padded.setAll(data.length, List.filled(padLen, padLen));
    return padded;
  }

  static Uint8List _pkcs7Unpad(Uint8List paddedData) {
    final padLen = paddedData.last;
    return paddedData.sublist(0, paddedData.length - padLen);
  }

  static Uint8List _processBlocks(BlockCipher cipher, Uint8List input) {
    final output = Uint8List(input.length);
    for (int offset = 0; offset < input.length; offset += cipher.blockSize) {
      cipher.processBlock(input, offset, output, offset);
    }
    return output;
  }
}

/* 
  @hunterrkiller 
  call exp: 
      final hmac = CryptoService.generateHMAC("hello", "secretKey");
      final hash = CryptoService.generatePBKDF2("password", "salt123", 32, 10000);

      final encrypted = CryptoService.encryptAES256("My Secret", "aabbcc...32bytehexkey");
      final decrypted = CryptoService.decryptAES256(encrypted!['cipherText']!, encrypted['iv']!, "aabbcc...");

 */
