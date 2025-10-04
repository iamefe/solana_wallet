class TokenModel {
  final String mint;
  final String symbol;
  final String name;
  final int decimals;
  final int balance;
  final String? logoUri;

  TokenModel({
    required this.mint,
    required this.symbol,
    required this.name,
    required this.decimals,
    required this.balance,
    this.logoUri,
  });

  double get balanceInTokens {
    return balance / (10 ^ decimals);
  }

  String get formattedBalance {
    final tokenBalance = balance / (decimals == 0 ? 1 : (10 * decimals));
    return tokenBalance.toStringAsFixed(decimals > 4 ? 4 : decimals);
  }

  // Known token metadata
  static final Map<String, Map<String, String>> knownTokens = {
    // USDC (Devnet)
    'Gh9ZwEmdLJ8DscKNTkTqPbNwLNNBjuSzaG9Vp2KGtKJr': {
      'symbol': 'USDC',
      'name': 'USD Coin',
      'decimals': '6',
    },
    // USDT (Devnet)
    'EJwZgeZrdC8TXTQbQBoL6bfuAnFUUy1PVCMB4DYPzVaS': {
      'symbol': 'USDT',
      'name': 'Tether USD',
      'decimals': '6',
    },
  };

  factory TokenModel.fromMintAndBalance({
    required String mint,
    required int balance,
  }) {
    final metadata = knownTokens[mint];

    return TokenModel(
      mint: mint,
      symbol: metadata?['symbol'] ?? 'Unknown',
      name: metadata?['name'] ?? 'Unknown Token',
      decimals: int.tryParse(metadata?['decimals'] ?? '0') ?? 0,
      balance: balance,
    );
  }
}
