import 'package:flutter/material.dart';

class AppColors {
  static Color? backgroundColor = Colors.grey[200];
  static const Color appMainDark = Color(0xFF04672B);
  static const Color appMainMid = Color(0xFF0A8F3C);
  static const Color appMainLight = Color(0xFF34D058);

  static Color? scaffoldColor = Color.fromARGB(255, 238, 246, 255);
  static const LinearGradient appMainGradient = LinearGradient(
    colors: [
      appMainDark,
      appMainMid,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomLeft,
  );
}
