class TransactionModel {
  final String signature;
  final int slot;
  final int blockTime;
  final String? err;
  final String? memo;

  TransactionModel({
    required this.signature,
    required this.slot,
    required this.blockTime,
    this.err,
    this.memo,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      signature: json['signature'] ?? '',
      slot: json['slot'] ?? 0,
      blockTime: json['blockTime'] ?? 0,
      err: json['err']?.toString(),
      memo: json['memo']?.toString(),
    );
  }

  bool get isSuccess => err == null;

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(blockTime * 1000);

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  String get shortSignature {
    if (signature.length <= 13) return signature;
    return '${signature.substring(0, 6)}...${signature.substring(signature.length - 4)}';
  }
}
