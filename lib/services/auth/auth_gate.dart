import 'package:talksy/pages/home_page.dart';
import 'package:talksy/pages/waiting_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:talksy/services/auth/login_or_register.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final user = snapshot.data!;
            if (user.emailVerified) {
              return const HomePage();
            } else {
              return const WaitingScreen();
            }
          } else {
            return const LoginOrRegister();
          }
        },
      ),
    );
  }
}
