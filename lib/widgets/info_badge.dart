import 'package:flutter/material.dart';

class InfoBadge extends StatelessWidget {
  final String teks;
  final Color warnaLatar;
  final Color warnaTeks;

  const InfoBadge({
    super.key,
    required this.teks,
    this.warnaLatar = const Color(0xFFE3F5E7),
    this.warnaTeks = const Color(0xFF0A6A2C),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: warnaTeks,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}