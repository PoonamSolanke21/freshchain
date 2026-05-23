import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:freshchain/shared/sing_in/singin_one.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/data/theme_notifier.dart';
import 'package:freshchain/admin/admin_dashboard.dart';
import 'package:freshchain/user/provider/wishlist_provider.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/main_page.dart';
import 'package:freshchain/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const FreshChainApp(),
    ),
  );
}

class FreshChainApp extends StatelessWidget {
  const FreshChainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    const primaryGreen = Color(0xFF2E7D32);
    const darkBg = Color(0xFF121212);
    const darkCard = Color(0xFF1E1E1E);
    const lightBg = Color(0xFFF8F9FA);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FreshChain Market',
      themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          surface: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          brightness: Brightness.dark,
          primary: primaryGreen,
          surface: darkCard,
        ),
      ),
      home:  SplashScreen(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          if (user.email == "admin@gmail.com") {
            return const AdminDashboard();
          } else {
            return const MainPage();
          }
        }
        return const SingIn_One();
      },
    );
  }
}