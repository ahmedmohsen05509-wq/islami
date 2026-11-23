import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/azkar_model.dart';
import 'azkar_details_screen.dart';

class AzkarTab extends StatefulWidget {
  const AzkarTab({super.key});

  @override
  State<AzkarTab> createState() => _AzkarTabState();
}

class _AzkarTabState extends State<AzkarTab> {
  Map<String, List<ZikrItem>> _azkarMap = {};
  bool _isLoading = true;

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
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _azkarMap.keys.toList();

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
          const SizedBox(height: 16),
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

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : categories.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'جاري تحميل الأذكار والأدعية...',
                              style: TextStyle(color: AppColors.white, fontSize: 18),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _isLoading = true;
                                });
                                _loadAzkarJson();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                              ),
                              child: const Text('إعادة المحاولة', style: TextStyle(color: AppColors.black)),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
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
          ),
        ],
      ),
    );
  }
}
