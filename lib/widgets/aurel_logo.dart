import 'package:flutter/material.dart';

class AurelLogo extends StatelessWidget {
  final double size;
  const AurelLogo({super.key, this.size = 60.0});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
