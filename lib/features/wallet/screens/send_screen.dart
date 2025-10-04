import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solana_wallet/services/wallet_service.dart';
import 'package:solana_wallet/services/solana_service.dart';

class SendScreen extends StatefulWidget {
  const SendScreen({super.key});

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  final _walletService = WalletService();
  final _solanaService = SolanaService();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int _balance = 0;
  String? _privateKey;
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadWalletData() async {
    try {
      final wallet = await _walletService.getCurrentWallet();
      if (wallet != null) {
        _privateKey = wallet['privateKey'];
        final publicKey = wallet['publicKey'];
        final balance = await _solanaService.getBalance(publicKey!);
        setState(() {
          _balance = balance;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading wallet: $e')),
        );
      }
    }
  }

  void _setMaxAmount() {
    // Reserve 0.000005 SOL (5000 lamports) for transaction fee
    final maxSendable = _balance - 5000;
    if (maxSendable > 0) {
      final solAmount = _solanaService.lamportsToSol(maxSendable);
      _amountController.text = solAmount.toStringAsFixed(9);
    }
  }

  Future<void> _showConfirmationDialog() async {
    final recipient = _recipientController.text.trim();
    final amountStr = _amountController.text.trim();
    final amountSol = double.tryParse(amountStr) ?? 0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Transaction'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You are about to send:'),
            const SizedBox(height: 16),
            _InfoRow(label: 'Amount', value: '$amountSol SOL'),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'To',
              value:
                  '${recipient.substring(0, 6)}...${recipient.substring(recipient.length - 4)}',
            ),
            const SizedBox(height: 8),
            const _InfoRow(label: 'Network Fee', value: '~0.000005 SOL'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _sendTransaction();
    }
  }

  Future<void> _sendTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_privateKey == null) return;

    setState(() {
      _isSending = true;
    });

    try {
      final recipient = _recipientController.text.trim();
      final amountStr = _amountController.text.trim();
      final amountSol = double.parse(amountStr);
      final lamports = _solanaService.solToLamports(amountSol);

      final signature = await _solanaService.sendTransaction(
        fromPrivateKey: _privateKey!,
        toPublicKey: recipient,
        lamports: lamports,
      );

      if (mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 28),
                const SizedBox(width: 8),
                const Text('Success!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Transaction sent successfully!'),
                const SizedBox(height: 16),
                const Text(
                  'Signature:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    signature,
                    style:
                        const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: signature));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Signature copied!')),
                  );
                },
                child: const Text('Copy Signature'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(
                      context, true); // Return to home with refresh flag
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.error, color: Colors.red, size: 28),
                const SizedBox(width: 8),
                const Text('Error'),
              ],
            ),
            content: Text('Failed to send transaction:\n\n$e'),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final solBalance = _solanaService.lamportsToSol(_balance);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send SOL'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Balance Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Available Balance',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${solBalance.toStringAsFixed(4)} SOL',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Recipient Address
              TextFormField(
                controller: _recipientController,
                decoration: const InputDecoration(
                  labelText: 'Recipient Address',
                  hintText: 'Enter Solana address',
                  prefixIcon: Icon(Icons.account_circle),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter recipient address';
                  }
                  if (!_solanaService.isValidAddress(value.trim())) {
                    return 'Invalid Solana address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Amount (SOL)',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.attach_money),
                  suffixIcon: TextButton(
                    onPressed: _setMaxAmount,
                    child: const Text('MAX'),
                  ),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter amount';
                  }
                  final amount = double.tryParse(value.trim());
                  if (amount == null || amount <= 0) {
                    return 'Please enter valid amount';
                  }
                  final lamports = _solanaService.solToLamports(amount);
                  if (lamports > _balance - 5000) {
                    return 'Insufficient balance (including fees)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Fee Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Network fee: ~0.000005 SOL',
                        style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Send Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _showConfirmationDialog,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Send Transaction',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
