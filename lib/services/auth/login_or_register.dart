import 'package:flutter/material.dart';
import 'package:talksy/pages/register_page.dart';
import 'package:talksy/pages/login_page.dart';

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  bool showLoginPage = true;

  void togglePage() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  Widget build(BuildContext context) {
  return showLoginPage
      ? LoginPage(
          key: const ValueKey('login'),
          ontap: togglePage,
        )
      : RegisterPage(
          key: const ValueKey('register'),
          ontap: togglePage,
        );
}

}
