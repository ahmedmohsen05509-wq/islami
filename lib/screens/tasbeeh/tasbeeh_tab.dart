import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';

class TasbeehTab extends StatefulWidget {
  const TasbeehTab({super.key});

  @override
  State<TasbeehTab> createState() => _TasbeehTabState();
}

class _TasbeehTabState extends State<TasbeehTab> {
  int _counter = 0;
  int _phraseIndex = 0;
  double _rotationAngle = 0;

  final List<String> _phrases = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
  ];

  void _onTapSebha() {
    setState(() {
      _counter++;
      _rotationAngle += math.pi / 16;
      if (_counter >= 33) {
        _counter = 0;
        _phraseIndex = (_phraseIndex + 1) % _phrases.length;
      }
    });
  }

  void _reset() {
    setState(() {
      _counter = 0;
      _phraseIndex = 0;
      _rotationAngle = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Header Logo
          Center(
            child: Image.asset(
              AppAssets.welcome,
              height: 50,
              errorBuilder: (_, __, ___) => const Text(
                'ISLAMI',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'سَبِّحِ اسْمَ رَبِّكَ الْأَعْلَى',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna',
            ),
          ),
          const Spacer(),

          // Interactive Sebha Counter Area
          GestureDetector(
            onTap: _onTapSebha,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glow & Background shape
                Image.asset(
                  AppAssets.glow,
                  height: 280,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
                // Rotating Sebha Image
                Transform.rotate(
                  angle: _rotationAngle,
                  child: Image.asset(
                    AppAssets.kabba,
                    height: 220,
                    errorBuilder: (_, __, ___) => Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 4),
                      ),
                    ),
                  ),
                ),
                // Counter Display inside Sebha
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _phrases[_phraseIndex],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_counter',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Spacer(),

          // Phrase Selector Pills & Reset Button
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Current Phrase Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _phrases[_phraseIndex],
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Reset Button
              IconButton(
                onPressed: _reset,
                icon: const Icon(Icons.refresh, color: AppColors.primary, size: 30),
                tooltip: 'إعادة ضبط',
              ),
            ],
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
