import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/item_service.dart';
import 'auth/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ExpiryMinderApp());
}

class ExpiryMinderApp extends StatelessWidget {
  const ExpiryMinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        // We might want ItemService to depend on AuthService or token,
        // but for simplicity we can just read token from storage inside service or pass it.
        // Let's make ItemService also just a Provider.
        Provider<ItemService>(create: (_) => ItemService()),
      ],
      child: MaterialApp(
        title: 'Expiry Minder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode:
            ThemeMode.light, // Enforcing light mode for now as per design plan
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final loggedIn = await authService.isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _isLoggedIn! ? const DashboardScreen() : const LoginScreen();
  }
}
