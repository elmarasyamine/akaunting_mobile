import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/app_data_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/document_detail_screen.dart';
import 'screens/create_invoice_screen.dart';
import 'screens/create_contact_screen.dart';
import 'screens/create_transaction_screen.dart';
import 'screens/invoice_scan_screen.dart';
import 'screens/other_screens.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AkauntingApp());
}

class AkauntingApp extends StatelessWidget {
  const AkauntingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppDataProvider()),
      ],
      child: MaterialApp(
        title: 'Akaunting',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const _AppStartup(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/document-detail': (context) => const DocumentDetailScreen(),
          '/create-invoice': (context) => const CreateInvoiceScreen(),
          '/create-contact': (context) => const CreateContactScreen(),
          '/scan': (context) => const InvoiceScanScreen(),
          '/items': (context) => const ItemsScreen(),
          '/accounts': (context) => const AccountsScreen(),
          '/transactions': (context) => const TransactionsScreen(),
          '/create-transaction': (context) => const CreateTransactionScreen(),
          '/categories': (context) => const CategoriesScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
      ),
    );
  }
}

class _AppStartup extends StatefulWidget {
  const _AppStartup();

  @override
  State<_AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<_AppStartup> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    await auth.loadSavedCredentials();

    if (mounted) {
      if (auth.isLoggedIn) {
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: AppTheme.primaryColor,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Akaunting',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
