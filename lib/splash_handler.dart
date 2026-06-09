import 'package:flutter/material.dart';
import 'package:king_pulsa/pages/login_page.dart';
import 'package:king_pulsa/pages/splash.dart';

class SplashHandler extends StatelessWidget {
  const SplashHandler({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.delayed(const Duration(seconds: 3)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Splash();
        }

        return const LoginPage();
      },
    );
  }
}
