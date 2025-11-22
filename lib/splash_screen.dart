import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:shivathuli/Bottom_navigation.dart';
import 'package:shivathuli/services/my_audio_handler.dart';

class SplashScreen extends StatefulWidget {
  final MyAudioHandler audioHandler;

  const SplashScreen({super.key, required this.audioHandler});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  void _navigateToHome() {
    // This will wait for 3.5 seconds before navigating.
    // This duration gives the text animation time to complete.
    Timer(const Duration(milliseconds: 3500), () {
      // Use pushReplacement to prevent the user from going back to the splash screen.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BottomNavigationScreen(audioHandler: widget.audioHandler),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get the theme colors from the main context
    final primaryColor = Theme.of(context).primaryColor;
    final backgroundColor = Color(0xFFFEF6F0);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Lottie Animation
            Lottie.asset(
              'assets/json/ShivaGod.json', // Your Lottie file path
              width: 300,
              height: 150,
            ),
            const SizedBox(height: 14),

            // 2. Animated Text ("Shivathuli" appears letter by letter)
            AnimatedTextKit(
              totalRepeatCount: 1, // Run the animation only once
              animatedTexts: [
                TyperAnimatedText(
                  'SHIVATHULI',
                  textStyle: TextStyle(
                    fontFamily: 'Dheeran',
                    fontSize: 32.0,
                    fontWeight: FontWeight.bold,
                    color: primaryColor, // Use your primary theme color
                  ),
                  speed: const Duration(milliseconds: 200), // Speed of each letter appearing
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}