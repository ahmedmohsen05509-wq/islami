import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/sura_model.dart';

class SuraDetailsScreen extends StatefulWidget {
  final SuraModel sura;

  const SuraDetailsScreen({super.key, required this.sura});

  @override
  State<SuraDetailsScreen> createState() => _SuraDetailsScreenState();
}

class _SuraDetailsScreenState extends State<SuraDetailsScreen> {
  List<String> _verses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSuraContent();
    _saveLastRead();
  }

  Future<void> _loadSuraContent() async {
    try {
      final String content = await rootBundle.loadString(
        '${AppAssets.suraPrefix}${widget.sura.index}.txt',
      );

      List<String> lines = content
          .replaceAll('\uFEFF', '')
          .trim()
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      // RegEx pattern to match Bismillah in different diacritic styles
      final bismillahRegExp = RegExp(
        r'^(بِسْمِ\s+اللَّهِ\s+الرَّحْمَنِ\s+الرَّحِيمِ|بِسۡمِ\s+ٱللَّهِ\s+ٱلرَّحۡمَـٰنِ\s+ٱلرَّحِیمِ|بِسْمِ\s+اللَّهِ\s+الرَّحْمَٰنِ\s+الرَّحِيمِ)\s*',
      );

      if (lines.isNotEmpty) {
        if (bismillahRegExp.hasMatch(lines[0])) {
          final stripped = lines[0].replaceFirst(bismillahRegExp, '').trim();
          if (stripped.isEmpty) {
            lines.removeAt(0); // If line 1 was solely Bismillah
          } else {
            lines[0] = stripped; // If Bismillah was prefixed to verse 1
          }
        }
      }

      setState(() {
        _verses = lines;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_sura_index', widget.sura.index);
    await prefs.setString('last_sura_arabic', widget.sura.arabicName);
    await prefs.setString('last_sura_english', widget.sura.englishName);
    await prefs.setInt('last_sura_ayahs', widget.sura.ayahsCount);
  }

  String _buildFullSuraText() {
    return List.generate(_verses.length, (i) {
      return '[${i + 1}] ${_verses[i]}';
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final bool showBismillah = widget.sura.index != 9; // Show Bismillah for all suras except At-Tawbah

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.sura.englishName,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Header Corner Ornaments & Arabic Sura Name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    AppAssets.shape4,
                    height: 85,
                    errorBuilder: (_, __, ___) => const SizedBox(width: 40),
                  ),
                  Expanded(
                    child: Text(
                      widget.sura.arabicName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna',
                      ),
                    ),
                  ),
                  Image.asset(
                    AppAssets.shape7,
                    height: 85,
                    errorBuilder: (_, __, ___) => const SizedBox(width: 40),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Separated Bismillah Header (Top Header for all Suras except At-Tawbah)
            if (showBismillah) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 20.0),
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna',
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Continuous Quran Verses Text Body
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                      child: Text(
                        _buildFullSuraText(),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna',
                          height: 2.2,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
