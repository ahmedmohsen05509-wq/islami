import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/sura_model.dart';
import 'sura_details_screen.dart';

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  final TextEditingController _searchController = TextEditingController();
  List<SuraModel> _filteredSuras = SuraModel.allSuras;

  int? _lastSuraIndex;
  String? _lastSuraArabic;
  String? _lastSuraEnglish;
  int? _lastSuraAyahs;

  @override
  void initState() {
    super.initState();
    _loadLastRead();
  }

  Future<void> _loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt('last_sura_index');
    if (idx != null && idx >= 1 && idx <= 114) {
      setState(() {
        _lastSuraIndex = idx;
        _lastSuraArabic = prefs.getString('last_sura_arabic');
        _lastSuraEnglish = prefs.getString('last_sura_english');
        _lastSuraAyahs = prefs.getInt('last_sura_ayahs');
      });
    }
  }

  void _filterSuras(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredSuras = SuraModel.allSuras;
      } else {
        _filteredSuras = SuraModel.allSuras.where((sura) {
          final q = query.toLowerCase();
          return sura.arabicName.contains(query) ||
              sura.englishName.toLowerCase().contains(q) ||
              sura.index.toString() == query.trim();
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          // Logo Header
          Center(
            child: Image.asset(
              AppAssets.welcome,
              height: 50,
              errorBuilder: (_, __, ___) => SvgPicture.asset(
                AppAssets.logo,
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
          ),
          const SizedBox(height: 16),
          // Search Field
          TextField(
            controller: _searchController,
            onChanged: _filterSuras,
            style: const TextStyle(color: AppColors.white),
            decoration: InputDecoration(
              hintText: 'Sura Name or Index',
              hintStyle: TextStyle(color: AppColors.textGray.withValues(alpha: 0.6)),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              fillColor: AppColors.surface,
              filled: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Most Recently Read Card
          if (_lastSuraIndex != null &&
              _lastSuraIndex! >= 1 &&
              _lastSuraIndex! <= 114 &&
              _searchController.text.isEmpty) ...[
            const Text(
              'Most Recently',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final sura = SuraModel.allSuras[_lastSuraIndex! - 1];
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SuraDetailsScreen(sura: sura),
                  ),
                );
                _loadLastRead();
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _lastSuraEnglish ?? '',
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _lastSuraArabic ?? '',
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_lastSuraAyahs ?? 0} Verses',
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      AppAssets.quranSura,
                      height: 80,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.menu_book,
                        size: 60,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          const Text(
            'Suras List',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Suras List
          Expanded(
            child: ListView.separated(
              itemCount: _filteredSuras.length,
              separatorBuilder: (context, index) => const Divider(
                color: AppColors.surface,
                thickness: 1,
              ),
              itemBuilder: (context, index) {
                final sura = _filteredSuras[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SuraDetailsScreen(sura: sura),
                      ),
                    );
                    _loadLastRead();
                  },
                  leading: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Text(
                      '${sura.index}',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    sura.englishName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${sura.ayahsCount} Verses',
                    style: TextStyle(
                      color: AppColors.textGray.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  trailing: Text(
                    sura.arabicName,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
