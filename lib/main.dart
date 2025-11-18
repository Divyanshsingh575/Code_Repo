import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'first_page.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> checkLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final loginTimestamp = prefs.getString('loginTimestamp');

    if (isLoggedIn && loginTimestamp != null) {
      final lastLogin = DateTime.parse(loginTimestamp);
      final difference = DateTime.now().difference(lastLogin);

      // Check if within 30 days
      if (difference.inDays <= 30) {
        return true;
      } else {
        // Clear login state if expired
        await prefs.clear();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ScanBizzy',
      theme: ThemeData(useMaterial3: true),
      home: FutureBuilder<bool>(
        future: checkLoginState(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return snapshot.data == true
              ? const ScanBizzyHome()
              : const FirstPage();
        },
      ),
    );
  }
}
