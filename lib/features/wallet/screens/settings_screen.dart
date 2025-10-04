import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solana_wallet/services/wallet_service.dart';
import 'package:solana_wallet/services/storage_service.dart';
import 'package:solana_wallet/services/solana_service.dart';
import 'package:solana_wallet/features/onboarding/screens/welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final ThemeMode currentTheme;

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.currentTheme,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _walletService = WalletService();
  final _storageService = StorageService();
  final _solanaService = SolanaService();

  String? _mnemonic;
  SolanaNetwork _currentNetwork = SolanaNetwork.devnet;

  @override
  void initState() {
    super.initState();
    _currentNetwork = _solanaService.currentNetwork;
  }

  Future<void> _showSeedPhrase() async {
    // Show password confirmation first (in production)
    final mnemonic = await _storageService.getMnemonic();

    if (mnemonic == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No seed phrase found')),
        );
      }
      return;
    }

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 8),
              Text('Recovery Phrase'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Never share your recovery phrase!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    mnemonic,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: mnemonic));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              },
              child: const Text('Copy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out? Make sure you have backed up your recovery phrase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _walletService.deleteWallet();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (route) => false,
        );
      }
    }
  }

  void _switchNetwork(SolanaNetwork network) {
    setState(() {
      _currentNetwork = network;
    });
    _solanaService.switchNetwork(network);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Switched to ${network.name.toUpperCase()}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Appearance Section
          _SectionHeader(title: 'Appearance'),
          _SettingsTile(
            icon: Icons.brightness_6,
            title: 'Theme',
            subtitle: widget.currentTheme == ThemeMode.system
                ? 'System'
                : widget.currentTheme == ThemeMode.dark
                    ? 'Dark'
                    : 'Light',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Choose Theme'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<ThemeMode>(
                        title: const Text('System'),
                        value: ThemeMode.system,
                        groupValue: widget.currentTheme,
                        onChanged: (value) {
                          if (value != null) {
                            widget.onThemeChanged(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Light'),
                        value: ThemeMode.light,
                        groupValue: widget.currentTheme,
                        onChanged: (value) {
                          if (value != null) {
                            widget.onThemeChanged(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Dark'),
                        value: ThemeMode.dark,
                        groupValue: widget.currentTheme,
                        onChanged: (value) {
                          if (value != null) {
                            widget.onThemeChanged(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Network Section
          _SectionHeader(title: 'Network'),
          _SettingsTile(
            icon: Icons.network_check,
            title: 'Network',
            subtitle: _currentNetwork.name.toUpperCase(),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Choose Network'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<SolanaNetwork>(
                        title: const Text('Mainnet Beta'),
                        subtitle: const Text('Real transactions'),
                        value: SolanaNetwork.mainnet,
                        groupValue: _currentNetwork,
                        onChanged: (value) {
                          if (value != null) {
                            _switchNetwork(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                      RadioListTile<SolanaNetwork>(
                        title: const Text('Devnet'),
                        subtitle: const Text('For development'),
                        value: SolanaNetwork.devnet,
                        groupValue: _currentNetwork,
                        onChanged: (value) {
                          if (value != null) {
                            _switchNetwork(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                      RadioListTile<SolanaNetwork>(
                        title: const Text('Testnet'),
                        subtitle: const Text('For testing'),
                        value: SolanaNetwork.testnet,
                        groupValue: _currentNetwork,
                        onChanged: (value) {
                          if (value != null) {
                            _switchNetwork(value);
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Security Section
          _SectionHeader(title: 'Security'),
          _SettingsTile(
            icon: Icons.key,
            title: 'Show Recovery Phrase',
            subtitle: 'View your 12-word recovery phrase',
            onTap: _showSeedPhrase,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),

          // About Section
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0',
          ),

          const SizedBox(height: 32),

          // Sign Out Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.red, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
