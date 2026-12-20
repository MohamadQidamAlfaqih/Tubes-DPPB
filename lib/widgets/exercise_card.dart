import 'package:flutter/material.dart';

class ExerciseCard extends StatelessWidget {
  final String judul;
  final String subjudul;
  final double progress;
  final IconData ikon;
  final VoidCallback onTap;

  const ExerciseCard({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.progress,
    required this.onTap,
    this.ikon = Icons.fitness_center,
  });

  static const Color _hijauUtama = Color(0xFF0A6A2C);
  static const Color _hijauMuda = Color(0xFFE3F5E7);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _hijauMuda,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ikon, color: _hijauUtama, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                judul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subjudul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(_hijauUtama),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}