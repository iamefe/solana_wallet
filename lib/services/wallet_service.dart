import 'package:bip39/bip39.dart' as bip39;
import 'package:ed25519_hd_key/ed25519_hd_key.dart';
import 'package:solana/solana.dart';
import 'package:hex/hex.dart';
import 'package:solana_wallet/services/storage_service.dart';

class WalletService {
  static final WalletService _instance = WalletService._internal();
  factory WalletService() => _instance;
  WalletService._internal();

  final _storage = StorageService();

  // Generate new mnemonic
  String generateMnemonic() {
    return bip39.generateMnemonic();
  }

  // Validate mnemonic
  bool validateMnemonic(String mnemonic) {
    return bip39.validateMnemonic(mnemonic);
  }

  // Create wallet from mnemonic
  Future<Map<String, String>> createWalletFromMnemonic(String mnemonic) async {
    // Validate mnemonic
    if (!validateMnemonic(mnemonic)) {
      throw Exception('Invalid mnemonic phrase');
    }

    // Generate seed from mnemonic
    final seed = bip39.mnemonicToSeed(mnemonic);

    // Derive key using BIP44 path for Solana: m/44'/501'/0'/0'
    final derivedKey =
        await ED25519_HD_KEY.derivePath("m/44'/501'/0'/0'", seed);

    // Create keypair
    final privateKey = derivedKey.key;
    final keyPair =
        await Ed25519HDKeyPair.fromPrivateKeyBytes(privateKey: privateKey);

    // Get public key
    final publicKey = keyPair.address;

    // Convert to hex strings for storage
    final privateKeyHex = HEX.encode(privateKey);

    // Save to secure storage
    await _storage.saveMnemonic(mnemonic);
    await _storage.saveKeys(privateKeyHex, publicKey);

    return {
      'mnemonic': mnemonic,
      'privateKey': privateKeyHex,
      'publicKey': publicKey,
    };
  }

  // Get current wallet
  Future<Map<String, String>?> getCurrentWallet() async {
    final mnemonic = await _storage.getMnemonic();
    final privateKey = await _storage.getPrivateKey();
    final publicKey = await _storage.getPublicKey();

    if (mnemonic == null || privateKey == null || publicKey == null) {
      return null;
    }

    return {
      'mnemonic': mnemonic,
      'privateKey': privateKey,
      'publicKey': publicKey,
    };
  }

  // Delete wallet
  Future<void> deleteWallet() async {
    await _storage.deleteWallet();
  }
}
