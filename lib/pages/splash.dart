import 'package:flutter/material.dart';
import '../utils/color.dart';

class Splash extends StatelessWidget {
  const Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGold,
      body: Center(child: Image.asset("assets/images/logo.png", width: 180)),
    );
  }
}
