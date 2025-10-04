import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solana_wallet/core/theme/app_theme.dart';
import 'package:solana_wallet/core/providers/theme_provider.dart';
import 'package:solana_wallet/features/onboarding/screens/splash_screen.dart';
import 'package:solana_wallet/services/storage_service.dart';
import 'package:solana_wallet/features/wallet/screens/wallet_home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SolanaWalletApp(),
    ),
  );
}

class SolanaWalletApp extends StatefulWidget {
  const SolanaWalletApp({super.key});

  @override
  State<SolanaWalletApp> createState() => _SolanaWalletAppState();
}

class _SolanaWalletAppState extends State<SolanaWalletApp> {
  final _themeProvider = ThemeProvider();
  final _storageService = StorageService();
  bool _isChecking = true;
  bool _hasWallet = false;

  @override
  void initState() {
    super.initState();
    _checkWallet();
  }

  Future<void> _checkWallet() async {
    await Future.delayed(const Duration(seconds: 1));

    final hasWallet = await _storageService.hasWallet();
    setState(() {
      _hasWallet = hasWallet;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeProvider,
      builder: (context, _) {
        return MaterialApp(
          title: 'Solana Wallet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeProvider.themeMode,
          home: _isChecking
              ? const SplashScreen()
              : _hasWallet
                  ? const WalletHomeScreen()
                  : const SplashScreen(),
          builder: (context, child) {
            return ThemeProviderScope(
              themeProvider: _themeProvider,
              child: child!,
            );
          },
        );
      },
    );
  }
}

class ThemeProviderScope extends InheritedWidget {
  final ThemeProvider themeProvider;

  const ThemeProviderScope({
    required this.themeProvider,
    required super.child,
  });

  static ThemeProvider of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ThemeProviderScope>()!
        .themeProvider;
  }

  @override
  bool updateShouldNotify(ThemeProviderScope oldWidget) {
    return themeProvider != oldWidget.themeProvider;
  }
}
