import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'data/services/auth_service.dart';
import 'firebase_options.dart';
import 'presentation/screens/auth/email_verification_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Ensure any previously cached anonymous session cannot bypass email login
  final current = FirebaseAuth.instance.currentUser;
  if (current != null && current.isAnonymous) {
    await FirebaseAuth.instance.signOut();
  }

  runApp(const DilProtekApp());
}

class DilProtekApp extends StatelessWidget {
  const DilProtekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DilProtek',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: StreamBuilder<User?>(
        stream: AuthService().userChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null || user.isAnonymous) {
            return const LoginScreen();
          }

          if (!user.emailVerified) {
            return const EmailVerificationScreen();
          }

          return const HomeScreen();
        },
      ),
    );
  }
}
