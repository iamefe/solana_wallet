import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final _secureStorage = const FlutterSecureStorage();

  // Keys
  static const String _mnemonicKey = 'mnemonic';
  static const String _privateKeyKey = 'private_key';
  static const String _publicKeyKey = 'public_key';
  static const String _hasWalletKey = 'has_wallet';

  // Check if wallet exists
  Future<bool> hasWallet() async {
    final value = await _secureStorage.read(key: _hasWalletKey);
    return value == 'true';
  }

  // Save mnemonic
  Future<void> saveMnemonic(String mnemonic) async {
    await _secureStorage.write(key: _mnemonicKey, value: mnemonic);
    await _secureStorage.write(key: _hasWalletKey, value: 'true');
  }

  // Get mnemonic
  Future<String?> getMnemonic() async {
    return await _secureStorage.read(key: _mnemonicKey);
  }

  // Save keys
  Future<void> saveKeys(String privateKey, String publicKey) async {
    await _secureStorage.write(key: _privateKeyKey, value: privateKey);
    await _secureStorage.write(key: _publicKeyKey, value: publicKey);
  }

  // Get private key
  Future<String?> getPrivateKey() async {
    return await _secureStorage.read(key: _privateKeyKey);
  }

  // Get public key
  Future<String?> getPublicKey() async {
    return await _secureStorage.read(key: _publicKeyKey);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
  }

  // Delete wallet
  Future<void> deleteWallet() async {
    await _secureStorage.delete(key: _mnemonicKey);
    await _secureStorage.delete(key: _privateKeyKey);
    await _secureStorage.delete(key: _publicKeyKey);
    await _secureStorage.delete(key: _hasWalletKey);
  }
}
