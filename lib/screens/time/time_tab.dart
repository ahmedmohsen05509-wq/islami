import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/azkar_model.dart';
import '../azkar/azkar_details_screen.dart';

class TimeTab extends StatefulWidget {
  const TimeTab({super.key});

  @override
  State<TimeTab> createState() => _TimeTabState();
}

class _TimeTabState extends State<TimeTab> {
  Map<String, List<ZikrItem>> _azkarMap = {};
  bool _isLoadingAzkar = true;

  final List<Map<String, String>> _prayerTimes = const [
    {'name': 'الفجر', 'time': '04:58 AM'},
    {'name': 'الشروق', 'time': '06:24 AM'},
    {'name': 'الظهر', 'time': '11:45 AM'},
    {'name': 'العصر', 'time': '02:48 PM'},
    {'name': 'المغرب', 'time': '05:07 PM'},
    {'name': 'العشاء', 'time': '06:28 PM'},
  ];

  @override
  void initState() {
    super.initState();
    _loadAzkarJson();
  }

  Future<void> _loadAzkarJson() async {
    try {
      final jsonString = await rootBundle.loadString(AppAssets.azkarJson);
      final dynamic decoded = json.decode(jsonString);

      Map<String, List<ZikrItem>> parsed = {};
      if (decoded is Map) {
        decoded.forEach((categoryKey, value) {
          List<ZikrItem> items = [];
          if (value is List) {
            for (var item in value) {
              if (item is Map) {
                final mapItem = Map<String, dynamic>.from(item);
                final zikr = ZikrItem.fromJson(mapItem);
                if (zikr.content.isNotEmpty) {
                  items.add(zikr);
                }
              } else if (item is List) {
                for (var subItem in item) {
                  if (subItem is Map) {
                    final mapItem = Map<String, dynamic>.from(subItem);
                    final zikr = ZikrItem.fromJson(mapItem);
                    if (zikr.content.isNotEmpty) {
                      items.add(zikr);
                    }
                  }
                }
              }
            }
          }
          if (items.isNotEmpty) {
            parsed[categoryKey.toString()] = items;
          }
        });
      }

      if (mounted) {
        setState(() {
          _azkarMap = parsed;
          _isLoadingAzkar = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAzkar = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _azkarMap.keys.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 16),

          // Prayer Times Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(24),
              image: const DecorationImage(
                image: AssetImage(AppAssets.hadithBg),
                fit: BoxFit.cover,
                opacity: 0.15,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      AppAssets.mosque1,
                      height: 40,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                    const Column(
                      children: [
                        Text(
                          'مواقيت الصلاة',
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Janna',
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'القاهرة، مصر',
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 14,
                            fontFamily: 'Janna',
                          ),
                        ),
                      ],
                    ),
                    Image.asset(
                      AppAssets.mosque2,
                      height: 40,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.black, thickness: 1),
                const SizedBox(height: 12),

                // Prayer Times Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _prayerTimes.length,
                  itemBuilder: (context, index) {
                    final item = _prayerTimes[index];
                    final isNextPrayer = index == 3; // e.g. Asr
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isNextPrayer ? AppColors.black : AppColors.surface.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isNextPrayer ? AppColors.white : AppColors.black.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item['name']!,
                            style: TextStyle(
                              color: isNextPrayer ? AppColors.primary : AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['time']!,
                            style: TextStyle(
                              color: isNextPrayer ? AppColors.white : AppColors.black,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Azkar Section Title
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'الأذكار والأدعية',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Janna',
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Azkar Categories List under Prayer Times
          _isLoadingAzkar
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final catName = categories[index];
                    final count = _azkarMap[catName]?.length ?? 0;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AzkarDetailsScreen(
                              categoryName: catName,
                              azkarList: _azkarMap[catName]!,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.arrow_back_ios_new,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    catName,
                                    textAlign: TextAlign.right,
                                    textDirection: TextDirection.rtl,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$count أذكار',
                                    style: TextStyle(
                                      color: AppColors.textGray.withValues(alpha: 0.8),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
