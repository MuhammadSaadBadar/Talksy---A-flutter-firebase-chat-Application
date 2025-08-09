import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:flutter/material.dart';
import 'package:talksy/compoenets/my_textfield.dart';
import 'package:talksy/compoenets/my_button.dart';

class LoginPage extends StatefulWidget {
  final void Function()? ontap;

  LoginPage({super.key, required this.ontap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600), // flip duration
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _startRepeatingFlip();
  }

  void _startRepeatingFlip() async {
    // Store the mounted state locally since the widget might dispose while waiting
    bool isMounted = mounted;

    while (isMounted) {
      await Future.delayed(const Duration(seconds: 7));

      // Check mounted state again after delay
      if (!mounted) break;

      if (!_controller.isAnimating) {
        await _controller.forward();
        if (!mounted) break; // Check again after forward
        await _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // -------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                double angle = _animation.value * 3.1416; // 0 to 180°
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: Icon(
                    Icons.message,
                    size: 60,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              },
            ),

            const SizedBox(height: 50),

            // Welcome text
            Text(
              'Welcome Back',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                fontFamily: 'Times New Roman',
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            const SizedBox(height: 20),

            // Email text field
            MyTextfield(
              hintText: 'Email',
              obscureText: false,
              controller: emailController,
            ),

            const SizedBox(height: 20),

            // Password text field
            MyTextfield(
              hintText: 'Password',
              obscureText: true,
              controller: passwordController,
            ),

            const SizedBox(height: 20),

            // Login button
            MyButton(
              text: 'Login',
              onTap: () => login(context),
            ),

            // Register text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Don\'t have an account?',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                GestureDetector(
                  onTap: widget.ontap,
                  child: Text(
                    ' Register now',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //---------------
  void login(BuildContext context) async {
    final authservice = AuthService();
    final email = emailController.text.trim();
    final password = passwordController.text;

    // Email format validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await authservice.signInWithEmailPassword(email, password);
    } catch (e) {
      String errorMessage = 'Login failed';

      if (e.toString().contains('user-not-found') ||
          e.toString().contains('wrong-password')) {
        errorMessage = 'Invalid email or password';
      } else if (e.toString().contains('user-disabled')) {
        errorMessage = 'Account disabled';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage = 'Too many attempts. Try again later';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
