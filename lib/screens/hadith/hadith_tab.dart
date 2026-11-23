import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/hadith_model.dart';

class HadithTab extends StatefulWidget {
  const HadithTab({super.key});

  @override
  State<HadithTab> createState() => _HadithTabState();
}

class _HadithTabState extends State<HadithTab> {
  final PageController _pageController = PageController(viewportFraction: 0.82);
  List<HadithModel> _hadiths = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllHadiths();
  }

  Future<void> _loadAllHadiths() async {
    List<HadithModel> list = [];
    for (int i = 1; i <= 50; i++) {
      try {
        String content = await rootBundle.loadString('${AppAssets.hadeethPrefix}h$i.txt');
        content = content.replaceAll('\uFEFF', '').trim();
        final lines = content.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
        
        final title = lines.isNotEmpty ? lines[0] : 'الحديث $i';
        final body = lines.length > 1 ? lines.sublist(1).join('\n') : content;
        
        list.add(HadithModel(
          index: i,
          title: title,
          content: body,
        ));
      } catch (e) {
        // Skip missing
      }
    }

    if (mounted) {
      setState(() {
        _hadiths = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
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
        // Hadiths Carousel
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : _hadiths.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'جاري تحميل الأحاديث...',
                            style: TextStyle(color: AppColors.white, fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isLoading = true;
                              });
                              _loadAllHadiths();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            child: const Text('إعادة المحاولة', style: TextStyle(color: AppColors.black)),
                          ),
                        ],
                      ),
                    )
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: _hadiths.length,
                      itemBuilder: (context, index) {
                        final hadith = _hadiths[index];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(24),
                            image: const DecorationImage(
                              image: AssetImage(AppAssets.hadithBg),
                              fit: BoxFit.cover,
                              opacity: 0.15,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              children: [
                                // Card Header Title
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Image.asset(
                                      AppAssets.mosque1,
                                      height: 40,
                                      errorBuilder: (_, __, ___) => const SizedBox(),
                                    ),
                                    Flexible(
                                      child: Text(
                                        hadith.title,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: AppColors.black,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Janna',
                                        ),
                                      ),
                                    ),
                                    Image.asset(
                                      AppAssets.mosque2,
                                      height: 40,
                                      errorBuilder: (_, __, ___) => const SizedBox(),
                                    ),
                                  ],
                                ),
                                const Divider(color: AppColors.black, thickness: 1),
                                const SizedBox(height: 10),
                                // Scrollable Body
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Text(
                                      hadith.content,
                                      textAlign: TextAlign.center,
                                      textDirection: TextDirection.rtl,
                                      style: const TextStyle(
                                        color: AppColors.black,
                                        fontSize: 18,
                                        height: 1.8,
                                        fontFamily: 'Janna',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Index Badge
                                Text(
                                  '${index + 1} / ${_hadiths.length}',
                                  style: const TextStyle(
                                    color: AppColors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
