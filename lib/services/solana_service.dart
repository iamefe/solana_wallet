import 'package:solana/solana.dart';
import 'package:solana/encoder.dart';
import 'package:hex/hex.dart';

enum SolanaNetwork {
  mainnet,
  devnet,
  testnet,
}

class SolanaService {
  static final SolanaService _instance = SolanaService._internal();
  factory SolanaService() => _instance;
  SolanaService._internal();

  SolanaClient? _client;
  SolanaNetwork _currentNetwork = SolanaNetwork.devnet;

  // RPC endpoints
  static const String _mainnetRpc = 'https://api.mainnet-beta.solana.com';
  static const String _devnetRpc = 'https://api.devnet.solana.com';
  static const String _testnetRpc = 'https://api.testnet.solana.com';

  // Initialize client
  void initialize({SolanaNetwork network = SolanaNetwork.devnet}) {
    _currentNetwork = network;
    final rpcUrl = _getRpcUrl(network);
    _client = SolanaClient(
      rpcUrl: Uri.parse(rpcUrl),
      websocketUrl: Uri.parse(rpcUrl.replaceAll('https', 'wss')),
    );
  }

  String _getRpcUrl(SolanaNetwork network) {
    switch (network) {
      case SolanaNetwork.mainnet:
        return _mainnetRpc;
      case SolanaNetwork.devnet:
        return _devnetRpc;
      case SolanaNetwork.testnet:
        return _testnetRpc;
    }
  }

  SolanaClient get client {
    _client ??= SolanaClient(
      rpcUrl: Uri.parse(_devnetRpc),
      websocketUrl: Uri.parse(_devnetRpc.replaceAll('https', 'wss')),
    );
    return _client!;
  }

  // Get balance in lamports
  Future<int> getBalance(String publicKey) async {
    try {
      final balance = await client.rpcClient.getBalance(publicKey);
      return balance.value;
    } catch (e) {
      throw Exception('Failed to get balance: $e');
    }
  }

  // Convert lamports to SOL
  double lamportsToSol(int lamports) {
    return lamports / 1000000000;
  }

  // Convert SOL to lamports
  int solToLamports(double sol) {
    return (sol * 1000000000).toInt();
  }

  // Get recent blockhash
  Future<String> getRecentBlockhash() async {
    try {
      final response = await client.rpcClient.getLatestBlockhash();
      return response.value.blockhash;
    } catch (e) {
      throw Exception('Failed to get recent blockhash: $e');
    }
  }

  // Send transaction
  Future<String> sendTransaction({
    required String fromPrivateKey,
    required String toPublicKey,
    required int lamports,
  }) async {
    try {
      // Create keypair from private key
      final privateKeyBytes = HEX.decode(fromPrivateKey);
      final sender = await Ed25519HDKeyPair.fromPrivateKeyBytes(
        privateKey: privateKeyBytes,
      );

      // Create instruction
      final instruction = SystemInstruction.transfer(
        fundingAccount: sender.publicKey,
        recipientAccount: Ed25519HDPublicKey.fromBase58(toPublicKey),
        lamports: lamports,
      );

      // Get recent blockhash
      final blockhashResponse = await client.rpcClient.getLatestBlockhash();

      // Create message
      final message = Message(
        instructions: [instruction],
      );

      // Compile message
      final compiledMessage = message.compile(
        recentBlockhash: blockhashResponse.value.blockhash,
        feePayer: sender.publicKey,
      );

      // Sign the message
      final signature = await sender.sign(compiledMessage.toByteArray());

      // Create signed transaction
      final signedTx = SignedTx(
        compiledMessage: compiledMessage,
        signatures: [signature],
      );

      // Send transaction
      final txSignature = await client.rpcClient.sendTransaction(
        signedTx.encode(),
      );

      return txSignature;
    } catch (e) {
      throw Exception('Failed to send transaction: $e');
    }
  }

  // Request airdrop (devnet/testnet only)
  Future<String> requestAirdrop(String publicKey, int lamports) async {
    try {
      final signature = await client.rpcClient.requestAirdrop(
        publicKey,
        lamports,
      );
      return signature;
    } catch (e) {
      throw Exception('Failed to request airdrop: $e');
    }
  }

  // Get transaction history
  Future<List<Map<String, dynamic>>> getTransactionHistory(
      String publicKey) async {
    try {
      final signatures = await client.rpcClient.getSignaturesForAddress(
        publicKey,
        limit: 20,
      );

      // Convert the response to proper format
      return signatures.map((sig) {
        return {
          'signature': sig.signature,
          'slot': sig.slot,
          'blockTime': sig.blockTime ?? 0,
          'err': sig.err,
          'memo': sig.memo,
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to get transaction history: $e');
    }
  }

  // Validate Solana address
  bool isValidAddress(String address) {
    try {
      Ed25519HDPublicKey.fromBase58(address);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get current network
  SolanaNetwork get currentNetwork => _currentNetwork;

  // Switch network
  void switchNetwork(SolanaNetwork network) {
    initialize(network: network);
  }

  // Get SPL token accounts
  Future<List<Map<String, dynamic>>> getTokenAccounts(String publicKey) async {
    try {
      // For now, return empty list as token support requires additional setup
      // In production, you'd use getTokenAccountsByOwner from the RPC client
      return [];
    } catch (e) {
      throw Exception('Failed to get token accounts: $e');
    }
  }

  // Send SPL token transaction
  Future<String> sendTokenTransaction({
    required String fromPrivateKey,
    required String toPublicKey,
    required String mintAddress,
    required int amount,
  }) async {
    try {
      // Token transfers require additional setup
      // This is a placeholder for future implementation
      throw UnimplementedError('Token transfers coming soon');
    } catch (e) {
      throw Exception('Failed to send token transaction: $e');
    }
  }

  // Get associated token account address
  Future<Ed25519HDPublicKey> getAssociatedTokenAccount({
    required Ed25519HDPublicKey owner,
    required Ed25519HDPublicKey mint,
  }) async {
    // Placeholder for associated token account derivation
    return owner;
  }
}
