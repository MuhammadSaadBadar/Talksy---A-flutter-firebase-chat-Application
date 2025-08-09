import 'package:talksy/pages/waiting_screen.dart';
import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:flutter/material.dart';
import 'package:talksy/compoenets/my_textfield.dart';
import 'package:talksy/compoenets/my_button.dart';

class RegisterPage extends StatefulWidget {
  final void Function()? ontap;

  RegisterPage({super.key, required this.ontap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    print('RegisterPage: initState called'); // DEBUG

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
            // Place this at the top of your widget tree in build():
            // Replace the Icon with same animation as LoginPage
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                double angle = _animation.value * 3.1416;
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
              'Lets create an account',
              style: TextStyle(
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

            // confirmPassword text field
            MyTextfield(
              hintText: 'Confirm Password',
              obscureText: true,
              controller: confirmPasswordController,
            ),

            const SizedBox(height: 20),

            // Login button
            MyButton(
              text: 'Register',
              onTap: () => register(context),
            ),

            // Register text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                GestureDetector(
                  onTap: widget.ontap,
                  child: Text(
                    ' Login now',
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
  void register(BuildContext context) async {
    String email = emailController.text.trim();
    String password = passwordController.text;
    String confirmPassword = confirmPasswordController.text;

    // ✅ Basic validation
    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      showError(context, 'Please fill in all fields');
      return;
    }

    if (password != confirmPassword) {
      showError(context, 'Passwords do not match');
      return;
    }

    if (password.length < 8) {
      showError(context, 'Password must be at least 8 characters long');
      return;
    }

    final _auth = AuthService();
    try {
      await _auth.signUpWithEmailPassword(email, password);

      // ✅ Show success
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent. Please check your inbox.'),
          backgroundColor: Colors.orange,
        ),
      );

      // ✅ Navigate to WaitingScreen
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WaitingScreen()),
      );

      // ✅ Clear fields
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
    } catch (e) {
      // 🛑 Handle Firebase-specific errors
      String errorMessage = 'Registration failed';

      if (e.toString().contains('email-already-in-use')) {
        errorMessage = 'Email is already in use';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'The email address is not valid';
      } else if (e.toString().contains('weak-password')) {
        errorMessage = 'Password is too weak';
      } else if (e.toString().contains('operation-not-allowed')) {
        errorMessage = 'Email/password sign-up is disabled';
      } else {
        errorMessage = e.toString();
      }

      showError(context, errorMessage);
    }
  }

// Optional helper method-------------------------------------
  void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}