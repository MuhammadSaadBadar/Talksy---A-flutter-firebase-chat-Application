import 'package:talksy/services/auth/auth_gate.dart';
import 'package:talksy/firebase_options.dart';
import 'package:talksy/themes/light_mode.dart';
import 'package:talksy/themes/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context); // 👈 listen for changes

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeProvider.themeData, // 👈 use the dynamic theme
      home: AuthGate(),
    );
  }
}
